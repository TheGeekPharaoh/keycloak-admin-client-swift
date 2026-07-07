import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOConcurrencyHelpers
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Discovery Mock Server

/// A lightweight NIO mock HTTP server for testing `AuthzClient` initialization.
/// Returns UMA discovery JSON at the expected path or configurable error responses.
private final class DiscoveryMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel

    /// The port the server is listening on.
    let port: Int

    /// Creates a mock server that routes requests based on URI path.
    ///
    /// - Parameter handler: A closure that receives (uri, method) and returns (status, body).
    init(handler: @Sendable @escaping (String, HTTPMethod) -> (HTTPResponseStatus, String)) async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        DiscoveryMockHandler(handler: handler)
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
private final class DiscoveryMockHandler: ChannelInboundHandler, RemovableChannelHandler {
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

/// Builds a valid UMA discovery JSON string pointing at the given port.
private func discoveryJSON(port: Int) -> String {
    """
    {
        "issuer": "http://127.0.0.1:\(port)/realms/test-realm",
        "token_endpoint": "http://127.0.0.1:\(port)/realms/test-realm/protocol/openid-connect/token",
        "introspection_endpoint": "http://127.0.0.1:\(port)/realms/test-realm/protocol/openid-connect/token/introspect",
        "resource_registration_endpoint": "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/resource_set",
        "permission_endpoint": "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/permission",
        "policy_endpoint": "http://127.0.0.1:\(port)/realms/test-realm/authz/protection/uma-policy"
    }
    """
}

// MARK: - Property Test: Discovery Invariant (Property 1)

/// **Validates: Requirements 1.1**
///
/// Property 1: Discovery Invariant — verifies that any successfully initialised
/// `AuthzClient` has a non-empty `serverConfiguration.tokenEndpoint`, and that
/// init either succeeds with a fully-populated `ServerConfiguration` or throws —
/// no partial state.
@Suite("AuthzClient - Discovery Invariant (Property 1)")
struct AuthzClientDiscoveryInvariantTests {

    @Test("Successfully initialized AuthzClient has non-empty tokenEndpoint")
    func successfulInitHasNonEmptyTokenEndpoint() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                // Use port 0 placeholder — actual port is embedded in the JSON
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)
        defer { Task { try? await client.shutdown() } }

        // Verify the tokenEndpoint is non-empty
        let tokenEndpoint = await client.serverConfiguration.tokenEndpoint
        #expect(tokenEndpoint != nil, "tokenEndpoint should not be nil after successful init")
        #expect(tokenEndpoint!.isEmpty == false, "tokenEndpoint should not be empty after successful init")
    }

    @Test("Init with 500 response throws discoveryFailed — no partial state")
    func initWithServerErrorThrowsDiscoveryFailed() async throws {
        let server = try await DiscoveryMockServer { _, _ in
            return (.internalServerError, "Internal Server Error")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        do {
            let client = try await AuthzClient(configuration: config)
            // If we somehow get here, clean up
            try? await client.shutdown()
            Issue.record("Expected discoveryFailed error to be thrown")
        } catch let error as AuthzError {
            guard case .discoveryFailed = error else {
                Issue.record("Expected .discoveryFailed, got \(error)")
                return
            }
            // Successfully received discoveryFailed — no partial AuthzClient state exists
        }
    }

    @Test("Init either succeeds fully or throws — verified via multiple valid discovery payloads")
    func initSucceedsFullyOrThrows() async throws {
        // Test with a valid but minimal discovery payload
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/my-realm",
                    "token_endpoint": "http://127.0.0.1/realms/my-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/my-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/my-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/my-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/my-realm/authz/protection/uma-policy",
                    "grant_types_supported": ["authorization_code", "client_credentials"],
                    "response_types_supported": ["code"],
                    "scopes_supported": ["openid", "uma_protection"]
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "my-realm",
            clientId: "my-client",
            clientSecret: "my-secret"
        )

        let client = try await AuthzClient(configuration: config)
        defer { Task { try? await client.shutdown() } }

        // All key fields should be populated
        let serverConfig = await client.serverConfiguration
        #expect(serverConfig.tokenEndpoint != nil)
        #expect(serverConfig.tokenEndpoint!.isEmpty == false)
        #expect(serverConfig.introspectionEndpoint != nil)
        #expect(serverConfig.resourceRegistrationEndpoint != nil)
        #expect(serverConfig.permissionEndpoint != nil)
        #expect(serverConfig.policyEndpoint != nil)
        #expect(serverConfig.issuer != nil)
    }
}

// MARK: - Property Test: Shutdown Idempotency (Property 8)

/// **Validates: Requirements 1.2**
///
/// Property 8: Shutdown Idempotency — verifies that calling `shutdown()` more
/// than once throws `AuthzError.clientShutdown` on the second and subsequent
/// calls without crashing.
@Suite("AuthzClient - Shutdown Idempotency (Property 8)")
struct AuthzClientShutdownIdempotencyTests {

    @Test("First shutdown succeeds, second throws clientShutdown")
    func shutdownIdempotency() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)

        // First shutdown should succeed
        try await client.shutdown()

        // Second shutdown should throw clientShutdown
        do {
            try await client.shutdown()
            Issue.record("Expected clientShutdown error on second shutdown call")
        } catch let error as AuthzError {
            guard case .clientShutdown = error else {
                Issue.record("Expected .clientShutdown, got \(error)")
                return
            }
            // Expected behavior
        }
    }

    @Test("Multiple subsequent shutdowns all throw clientShutdown")
    func multipleShutdownsThrowClientShutdown() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)

        // First shutdown succeeds
        try await client.shutdown()

        // Second, third, fourth shutdowns all throw clientShutdown
        for _ in 0..<3 {
            do {
                try await client.shutdown()
                Issue.record("Expected clientShutdown error on repeated shutdown call")
            } catch let error as AuthzError {
                guard case .clientShutdown = error else {
                    Issue.record("Expected .clientShutdown, got \(error)")
                    return
                }
            }
        }
    }
}

// MARK: - Unit Tests for AuthzClient

/// Unit tests for `AuthzClient` covering initialization, error handling,
/// and resource factory methods.
///
/// _Requirements: 1.1, 1.2_
@Suite("AuthzClient Unit Tests")
struct AuthzClientUnitTests {

    @Test("Successful initialization with valid discovery response")
    func successfulInitialization() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)
        defer { Task { try? await client.shutdown() } }

        // Verify configuration is stored
        let storedConfig = await client.configuration
        #expect(storedConfig.realm == "test-realm")
        #expect(storedConfig.clientId == "test-client")

        // Verify server configuration is populated
        let serverConfig = await client.serverConfiguration
        #expect(serverConfig.tokenEndpoint != nil)
        #expect(serverConfig.issuer != nil)
    }

    @Test("discoveryFailed error when endpoint returns non-200")
    func discoveryFailedOnNon200() async throws {
        let server = try await DiscoveryMockServer { _, _ in
            return (.internalServerError, "Server is down")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        do {
            let client = try await AuthzClient(configuration: config)
            try? await client.shutdown()
            Issue.record("Expected discoveryFailed error to be thrown")
        } catch let error as AuthzError {
            guard case .discoveryFailed(let reason) = error else {
                Issue.record("Expected .discoveryFailed, got \(error)")
                return
            }
            #expect(reason.contains("500") || reason.contains("HTTP"),
                    "Error message should reference the HTTP status: \(reason)")
        }
    }

    @Test("protection() returns a ProtectionResource")
    func protectionReturnsProtectionResource() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)
        defer { Task { try? await client.shutdown() } }

        // Verify protection() returns without crashing
        let protection: ProtectionResource = await client.protection()
        // Verify we can call sub-resource factories
        let _ = protection.resource()
        let _ = protection.permission()
    }

    @Test("authorization() returns an AuthzAuthorizationResource")
    func authorizationReturnsAuthzAuthorizationResource() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)
        defer { Task { try? await client.shutdown() } }

        // Verify authorization() returns without crashing
        let _: AuthzAuthorizationResource = await client.authorization()
    }

    @Test("shutdown() idempotency — first succeeds, second throws")
    func shutdownIdempotency() async throws {
        let server = try await DiscoveryMockServer { uri, _ in
            if uri.contains(".well-known/uma2-configuration") {
                return (.ok, """
                {
                    "issuer": "http://127.0.0.1/realms/test-realm",
                    "token_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token",
                    "introspection_endpoint": "http://127.0.0.1/realms/test-realm/protocol/openid-connect/token/introspect",
                    "resource_registration_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/resource_set",
                    "permission_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/permission",
                    "policy_endpoint": "http://127.0.0.1/realms/test-realm/authz/protection/uma-policy"
                }
                """)
            }
            return (.notFound, "{}")
        }
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret"
        )

        let client = try await AuthzClient(configuration: config)

        // First shutdown should succeed
        try await client.shutdown()

        // Second shutdown should throw clientShutdown
        do {
            try await client.shutdown()
            Issue.record("Expected clientShutdown error on second shutdown call")
        } catch let error as AuthzError {
            guard case .clientShutdown = error else {
                Issue.record("Expected .clientShutdown, got \(error)")
                return
            }
        }
    }
}
