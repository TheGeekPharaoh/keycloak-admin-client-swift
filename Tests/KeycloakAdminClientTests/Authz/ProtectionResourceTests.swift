import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Authz Mock Server

/// A lightweight NIO mock HTTP server for testing Protection API sub-resources.
/// Routes requests based on URI and method to return appropriate canned responses.
private final class AuthzMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel

    /// The port the server is listening on.
    let port: Int

    init(handler: @Sendable @escaping (String, HTTPMethod) -> (HTTPResponseStatus, String)) async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        AuthzMockHandler(handler: handler)
                    )
                }
            }
            .childChannelOption(.socketOption(.so_reuseaddr), value: 1)

        self.channel = try await bootstrap.bind(host: "127.0.0.1", port: 0).get()
        self.port = channel.localAddress!.port!
    }

    func shutdown() async throws {
        try await channel.close()
        try await group.shutdownGracefully()
    }
}

/// NIO channel handler that routes requests through a provided handler closure.
private final class AuthzMockHandler: ChannelInboundHandler, RemovableChannelHandler {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let handler: @Sendable (String, HTTPMethod) -> (HTTPResponseStatus, String)
    private var currentURI: String = ""
    private var currentMethod: HTTPMethod = .GET

    init(handler: @Sendable @escaping (String, HTTPMethod) -> (HTTPResponseStatus, String)) {
        self.handler = handler
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head(let head):
            currentURI = head.uri
            currentMethod = head.method
        case .body:
            break
        case .end:
            let (status, responseBody) = handler(currentURI, currentMethod)
            let buffer = context.channel.allocator.buffer(string: responseBody)
            var headers = HTTPHeaders()
            headers.add(name: "Content-Type", value: "application/json")
            headers.add(name: "Content-Length", value: "\(buffer.readableBytes)")

            let head = HTTPResponseHead(version: .http1_1, status: status, headers: headers)
            context.write(wrapOutboundOut(.head(head)), promise: nil)
            context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
            context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
        }
    }
}

// MARK: - Test Helpers

/// Creates a test configuration for the mock server.
private func makeTestConfig(port: Int) -> AuthzClientConfiguration {
    AuthzClientConfiguration(
        authServerUrl: "http://127.0.0.1:\(port)",
        realm: "test-realm",
        clientId: "test-client",
        clientSecret: "test-secret"
    )
}

/// Creates a test server configuration pointing at the mock server.
private func makeServerConfig(port: Int) -> ServerConfiguration {
    ServerConfiguration(
        issuer: "http://127.0.0.1:\(port)/realms/test-realm",
        tokenEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/protocol/openid-connect/token",
        introspectionEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/protocol/openid-connect/token/introspect",
        resourceRegistrationEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/resource_set",
        permissionEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/permission",
        policyEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/uma-policy"
    )
}

// MARK: - PermissionResource Tests

/// Tests for `PermissionResource` input validation and behavior.
///
/// _Requirements: 4.1_
@Suite("PermissionResource")
struct PermissionResourceTests {

    @Test("create with empty array throws invalidArgument")
    func createEmptyArrayThrowsInvalidArgument() async throws {
        // This is a pure validation test — no server needed.
        let tokenManager = AuthzTokenManager(staticToken: "test-token")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let permissionResource = PermissionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://localhost:9999/permission"
        )

        do {
            _ = try await permissionResource.create([])
            Issue.record("Expected invalidArgument error to be thrown")
        } catch let error as AuthzError {
            guard case .invalidArgument(let message) = error else {
                Issue.record("Expected .invalidArgument, got \(error)")
                return
            }
            #expect(message.contains("empty"))
        }
    }

    @Test("create with non-empty array returns PermissionResponse")
    func createNonEmptyArrayReturnsPermissionResponse() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/permission") {
                return (.ok, """
                {"ticket":"test-permission-ticket-123"}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-token")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let permissionResource = PermissionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/permission"
        )

        let requests = [PermissionRequest(resourceId: "resource-1", scopes: ["read"])]
        let response = try await permissionResource.create(requests)

        #expect(response.ticket == "test-permission-ticket-123")
    }
}

// MARK: - ProtectionResource Introspection Tests

/// Tests for `ProtectionResource.introspectRequestingPartyToken`.
///
/// _Requirements: 4.3_
@Suite("ProtectionResource Introspection")
struct ProtectionResourceIntrospectionTests {

    @Test("introspectRequestingPartyToken decodes active token with permissions")
    func introspectDecodesActiveToken() async throws {
        let introspectionJSON = """
        {
            "active": true,
            "sub": "user-123",
            "exp": 1700000000,
            "iat": 1699990000,
            "jti": "token-id-abc",
            "iss": "http://localhost/realms/test",
            "permissions": [
                {
                    "rsid": "resource-1",
                    "rsname": "My Resource",
                    "scopes": ["read", "write"]
                }
            ]
        }
        """

        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/introspect") {
                return (.ok, introspectionJSON)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = makeTestConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protection = ProtectionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            configuration: config,
            serverConfiguration: serverConfig
        )

        let result = try await protection.introspectRequestingPartyToken("some-rpt-token")

        #expect(result.active == true)
        #expect(result.sub == "user-123")
        #expect(result.exp == 1700000000)
        #expect(result.iat == 1699990000)
        #expect(result.jti == "token-id-abc")
        #expect(result.permissions?.count == 1)
        #expect(result.permissions?[0].resourceId == "resource-1")
        #expect(result.permissions?[0].resourceName == "My Resource")
        #expect(result.permissions?[0].scopes == ["read", "write"])
    }

    @Test("introspectRequestingPartyToken decodes inactive token")
    func introspectDecodesInactiveToken() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/introspect") {
                return (.ok, """
                {"active": false}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = makeTestConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protection = ProtectionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            configuration: config,
            serverConfiguration: serverConfig
        )

        let result = try await protection.introspectRequestingPartyToken("expired-rpt")

        #expect(result.active == false)
        #expect(result.permissions == nil)
    }
}

// MARK: - ProtectedResource CRUD Tests

/// Tests for `ProtectedResource` CRUD operations with mock responses.
///
/// _Requirements: 4.2_
@Suite("ProtectedResource CRUD")
struct ProtectedResourceCRUDTests {

    @Test("create resource returns ResourceRepresentation with server-assigned id")
    func createReturnsResourceWithId() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/resource_set") {
                return (.created, """
                {"_id":"server-assigned-id-123","name":"Test Resource","uris":["/api/test"],"type":"http://example.com/resource"}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protectedResource = ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/resource_set"
        )

        let resource = ResourceRepresentation(name: "Test Resource", uris: ["/api/test"], type: "http://example.com/resource")
        let created = try await protectedResource.create(resource)

        #expect(created.id == "server-assigned-id-123")
        #expect(created.name == "Test Resource")
        #expect(created.uris == ["/api/test"])
    }

    @Test("findById returns the matching resource")
    func findByIdReturnsResource() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .GET && uri.contains("/resource_set/res-456") {
                return (.ok, """
                {"_id":"res-456","name":"Found Resource","type":"urn:example:resource"}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protectedResource = ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/resource_set"
        )

        let found = try await protectedResource.findById("res-456")

        #expect(found.id == "res-456")
        #expect(found.name == "Found Resource")
        #expect(found.type == "urn:example:resource")
    }

    @Test("delete sends DELETE request and succeeds")
    func deleteSucceeds() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .DELETE && uri.contains("/resource_set/res-789") {
                return (.noContent, "")
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protectedResource = ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/resource_set"
        )

        // Should not throw
        try await protectedResource.delete("res-789")
    }

    @Test("update with no id throws invalidArgument")
    func updateWithNoIdThrowsInvalidArgument() async throws {
        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protectedResource = ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://localhost:9999/resource_set"
        )

        let resource = ResourceRepresentation(name: "No ID Resource")

        do {
            try await protectedResource.update(resource)
            Issue.record("Expected invalidArgument error to be thrown")
        } catch let error as AuthzError {
            guard case .invalidArgument = error else {
                Issue.record("Expected .invalidArgument, got \(error)")
                return
            }
        }
    }
}

// MARK: - ProtectedResource Property Tests

/// Property test: Resource Identity (Property 6)
/// Verify that for any `ResourceRepresentation` created via `ProtectedResource.create(_:)`,
/// the returned representation has a non-nil `id` and a subsequent `findById(id)` returns the same `name`.
///
/// **Validates: Requirements 4.2**
@Suite("ProtectedResource Resource Identity Property")
struct ProtectedResourceIdentityPropertyTests {

    @Test("create returns non-nil id and findById returns same name", arguments: [
        "Test Resource",
        "My Protected API",
        "urn:example:special-chars/resource"
    ])
    func resourceIdentityProperty(resourceName: String) async throws {
        let serverAssignedId = UUID().uuidString

        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/resource_set") {
                // Simulate server assigning an ID and echoing back the resource
                return (.created, """
                {"_id":"\(serverAssignedId)","name":"\(resourceName)"}
                """)
            }
            if method == .GET && uri.contains("/resource_set/\(serverAssignedId)") {
                // Simulate findById returning the same resource
                return (.ok, """
                {"_id":"\(serverAssignedId)","name":"\(resourceName)"}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let protectedResource = ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/resource_set"
        )

        // Property: create returns a resource with a non-nil id
        let resource = ResourceRepresentation(name: resourceName)
        let created = try await protectedResource.create(resource)
        #expect(created.id != nil, "Created resource must have a non-nil id")

        // Property: findById(id) returns the same name
        let found = try await protectedResource.findById(created.id!)
        #expect(found.name == resourceName, "findById must return a resource with the same name as was created")
    }
}

// MARK: - AuthzPolicyResource CRUD Tests

/// Tests for `AuthzPolicyResource` CRUD operations with mock responses.
///
/// _Requirements: 4.4_
@Suite("AuthzPolicyResource CRUD")
struct AuthzPolicyResourceCRUDTests {

    @Test("create policy returns UmaPermissionRepresentation with id")
    func createPolicyReturnsWithId() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/uma-policy/resource-1") {
                return (.created, """
                {"id":"policy-001","name":"Read Policy","scopes":["read"],"roles":["user"]}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let policyResource = AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/uma-policy/resource-1",
            resourceId: "resource-1"
        )

        let policy = UmaPermissionRepresentation(name: "Read Policy", scopes: ["read"], roles: ["user"])
        let created = try await policyResource.create(policy)

        #expect(created.id == "policy-001")
        #expect(created.name == "Read Policy")
        #expect(created.scopes == ["read"])
        #expect(created.roles == ["user"])
    }

    @Test("findById returns the matching policy")
    func findByIdReturnsPolicy() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .GET && uri.contains("/uma-policy/resource-1/policy-002") {
                return (.ok, """
                {"id":"policy-002","name":"Write Policy","scopes":["write"],"groups":["admins"]}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let policyResource = AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/uma-policy/resource-1",
            resourceId: "resource-1"
        )

        let found = try await policyResource.findById("policy-002")

        #expect(found.id == "policy-002")
        #expect(found.name == "Write Policy")
        #expect(found.scopes == ["write"])
        #expect(found.groups == ["admins"])
    }

    @Test("delete policy succeeds")
    func deletePolicySucceeds() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .DELETE && uri.contains("/uma-policy/resource-1/policy-003") {
                return (.noContent, "")
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let policyResource = AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/uma-policy/resource-1",
            resourceId: "resource-1"
        )

        // Should not throw
        try await policyResource.delete("policy-003")
    }

    @Test("find returns matching policies")
    func findReturnsMatchingPolicies() async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .GET && uri.contains("/uma-policy/resource-1") && !uri.contains("policy-") {
                return (.ok, """
                [{"id":"p1","name":"Policy 1","scopes":["read"]},{"id":"p2","name":"Policy 2","scopes":["write"]}]
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let policyResource = AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/uma-policy/resource-1",
            resourceId: "resource-1"
        )

        let policies = try await policyResource.find()

        #expect(policies.count == 2)
        #expect(policies[0].id == "p1")
        #expect(policies[0].name == "Policy 1")
        #expect(policies[1].id == "p2")
        #expect(policies[1].name == "Policy 2")
    }

    @Test("update with no id throws invalidArgument")
    func updateWithNoIdThrowsInvalidArgument() async throws {
        let tokenManager = AuthzTokenManager(staticToken: "test-pat")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let policyResource = AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://localhost:9999/uma-policy/resource-1",
            resourceId: "resource-1"
        )

        let policy = UmaPermissionRepresentation(name: "No ID Policy")

        do {
            try await policyResource.update(policy)
            Issue.record("Expected invalidArgument error to be thrown")
        } catch let error as AuthzError {
            guard case .invalidArgument = error else {
                Issue.record("Expected .invalidArgument, got \(error)")
                return
            }
        }
    }
}

// MARK: - Property Test: Permission Ticket Non-empty (Property 5)

/// **Validates: Requirements 4.1**
///
/// Property 5: Permission Ticket Non-empty
/// Verifies that for all successful calls to `PermissionResource.create(_ requests:)`,
/// the returned `PermissionResponse.ticket` is non-empty, and empty input throws
/// `AuthzError.invalidArgument`.
@Suite("PermissionResource Property: Ticket Non-empty")
struct PermissionResourceTicketNonEmptyPropertyTests {

    /// Parametrized test: for varying request counts, the returned ticket is always non-empty.
    @Test("create with N requests returns non-empty ticket", arguments: [1, 2, 5])
    func createReturnsNonEmptyTicket(requestCount: Int) async throws {
        let server = try await AuthzMockServer { uri, method in
            if method == .POST && uri.contains("/permission") {
                return (.ok, """
                {"ticket":"ticket-\(requestCount)"}
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-token")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let permissionResource = PermissionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://127.0.0.1:\(server.port)/permission"
        )

        let requests = (1...requestCount).map { i in
            PermissionRequest(resourceId: "resource-\(i)", scopes: ["read"])
        }

        let response = try await permissionResource.create(requests)

        #expect(!response.ticket.isEmpty, "Ticket must be non-empty for \(requestCount) request(s)")
    }

    /// Verifies that empty input always throws `AuthzError.invalidArgument`.
    @Test("create with empty array throws invalidArgument")
    func createEmptyArrayThrowsInvalidArgument() async throws {
        let tokenManager = AuthzTokenManager(staticToken: "test-token")
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let permissionResource = PermissionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: "http://localhost:9999/permission"
        )

        do {
            _ = try await permissionResource.create([])
            Issue.record("Expected invalidArgument error to be thrown")
        } catch let error as AuthzError {
            guard case .invalidArgument(let message) = error else {
                Issue.record("Expected .invalidArgument, got \(error)")
                return
            }
            #expect(message.contains("empty"), "Error message should mention 'empty'")
        }
    }
}
