import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Test-Specific Mock Server

/// Configuration for how the mock server should respond to API requests (non-token requests).
struct MockAPIResponse: Sendable {
    let status: HTTPResponseStatus
    let headers: [(String, String)]
    let body: String?

    init(status: HTTPResponseStatus = .ok, headers: [(String, String)] = [], body: String? = nil) {
        self.status = status
        self.headers = headers
        self.body = body
    }
}

/// A lightweight HTTP server for testing. Responds to token endpoint requests with a
/// valid token, and to all other requests with a configurable canned API response.
///
/// The API response is immutable after initialization — create a new server instance
/// for each test scenario.
private final class TestMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel

    /// The port the server is listening on.
    let port: Int

    init(apiResponse: MockAPIResponse) async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        TestMockHandler(apiResponse: apiResponse)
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

/// NIO channel handler that responds to token endpoint requests with a valid token
/// and to all other requests with the configured API response.
private final class TestMockHandler: ChannelInboundHandler, RemovableChannelHandler {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let apiResponse: MockAPIResponse
    private var currentURI: String = ""

    /// The valid token JSON returned for token endpoint calls.
    private static let tokenResponseJSON = """
    {
        "access_token": "mock-test-token",
        "expires_in": 300,
        "refresh_expires_in": 1800,
        "refresh_token": "mock-refresh-token",
        "token_type": "Bearer",
        "not-before-policy": 0,
        "session_state": "session-abc",
        "scope": "openid"
    }
    """

    init(apiResponse: MockAPIResponse) {
        self.apiResponse = apiResponse
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head(let head):
            currentURI = head.uri
        case .body:
            break
        case .end:
            let isTokenRequest = currentURI.contains("/protocol/openid-connect/token")

            let status: HTTPResponseStatus
            let responseBody: String
            var extraHeaders: [(String, String)] = []

            if isTokenRequest {
                status = .ok
                responseBody = Self.tokenResponseJSON
            } else {
                status = apiResponse.status
                responseBody = apiResponse.body ?? ""
                extraHeaders = apiResponse.headers
            }

            let buffer = context.channel.allocator.buffer(string: responseBody)
            var headers = HTTPHeaders()
            headers.add(name: "Content-Type", value: "application/json")
            headers.add(name: "Content-Length", value: "\(buffer.readableBytes)")
            for (name, value) in extraHeaders {
                headers.add(name: name, value: value)
            }

            let head = HTTPResponseHead(version: .http1_1, status: status, headers: headers)
            context.write(wrapOutboundOut(.head(head)), promise: nil)
            context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
            context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
        }
    }
}

// MARK: - Test Helpers

/// A simple Codable struct for testing decode paths.
private struct TestDTO: Codable, Sendable, Equatable {
    let id: String
    let name: String
}

/// Creates a valid KeycloakConfiguration pointing at the given port.
private func makeConfig(port: Int) throws -> KeycloakConfiguration {
    try KeycloakConfiguration(
        serverURL: "http://127.0.0.1:\(port)",
        realm: "test-realm",
        clientId: "test-client",
        clientSecret: "test-secret",
        grantType: .clientCredentials
    )
}

// MARK: - HTTP Execution Path Tests

/// Tests for `KeycloakClient` HTTP execution methods.
///
/// _Requirements: 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8, 4.9_
@Suite("KeycloakClient HTTP Execution")
struct KeycloakClientHTTPTests {

    // MARK: - 2xx → decoded T returned (Requirement 4.2)

    @Test("execute with 2xx response decodes and returns T")
    func executeSuccessDecodesResponse() async throws {
        let dto = TestDTO(id: "user-1", name: "Alice")
        let dtoJSON = String(data: try JSONEncoder().encode(dto), encoding: .utf8)!

        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .ok, body: dtoJSON)
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        let result: TestDTO = try await client.execute(
            .GET,
            path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users",
            as: TestDTO.self
        )

        #expect(result == dto)
    }

    // MARK: - 401 → tokenManager.invalidate() called, .unauthorized thrown (Requirement 4.3)

    @Test("execute with 401 response invalidates token and throws unauthorized")
    func execute401ThrowsUnauthorized() async throws {
        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .unauthorized)
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        // Pre-populate a token so the execute call can proceed to the API call
        _ = try await client.tokenManager.validAccessToken()

        // Verify token is cached
        let tokenBefore = await client.tokenManager.currentToken
        #expect(tokenBefore != nil)

        // The API call returns 401
        do {
            let _: TestDTO = try await client.execute(
                .GET,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users",
                as: TestDTO.self
            )
            Issue.record("Expected unauthorized error to be thrown")
        } catch let error as KeycloakError {
            guard case .unauthorized = error else {
                Issue.record("Expected .unauthorized, got \(error)")
                return
            }
        }

        // Verify token was invalidated
        let tokenAfter = await client.tokenManager.currentToken
        #expect(tokenAfter == nil)
    }

    // MARK: - 4xx with decodable payload → .httpError(status:payload:) thrown (Requirement 4.4)

    @Test("execute with 4xx and decodable payload throws httpError with payload")
    func execute4xxWithPayloadThrowsHTTPError() async throws {
        let errorPayloadJSON = """
        {"error":"conflict","errorMessage":"User exists with same username"}
        """

        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .conflict, body: errorPayloadJSON)
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        do {
            let _: TestDTO = try await client.execute(
                .POST,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users",
                as: TestDTO.self
            )
            Issue.record("Expected httpError to be thrown")
        } catch let error as KeycloakError {
            guard case .httpError(let status, let payload) = error else {
                Issue.record("Expected .httpError case, got \(error)")
                return
            }
            #expect(status == 409)
            #expect(payload?.error == "conflict")
            #expect(payload?.errorMessage == "User exists with same username")
        }
    }

    // MARK: - 4xx with non-decodable payload → .httpError(status:nil) thrown (Requirement 4.4)

    @Test("execute with 4xx and non-decodable payload throws httpError with nil payload")
    func execute4xxWithNonDecodablePayloadThrowsHTTPError() async throws {
        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .badRequest, body: "not valid json!!!")
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        do {
            let _: TestDTO = try await client.execute(
                .POST,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users",
                as: TestDTO.self
            )
            Issue.record("Expected httpError to be thrown")
        } catch let error as KeycloakError {
            guard case .httpError(let status, let payload) = error else {
                Issue.record("Expected .httpError case, got \(error)")
                return
            }
            #expect(status == 400)
            #expect(payload == nil)
        }
    }

    // MARK: - 201 + Location header → last path component returned (Requirement 4.8)

    @Test("executeCreated with 201 and Location header returns last path component")
    func executeCreated201WithLocationReturnsID() async throws {
        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(
                status: .created,
                headers: [("Location", "http://127.0.0.1/admin/realms/test-realm/users/abc-123-def")]
            )
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        let createdId = try await client.executeCreated(
            .POST,
            path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users"
        )

        #expect(createdId == "abc-123-def")
    }

    // MARK: - 201 without Location → .httpError(status: 201, payload: nil) thrown (Requirement 4.9)

    @Test("executeCreated with 201 but no Location header throws httpError")
    func executeCreated201WithoutLocationThrowsError() async throws {
        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .created)
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        do {
            _ = try await client.executeCreated(
                .POST,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users"
            )
            Issue.record("Expected httpError to be thrown")
        } catch let error as KeycloakError {
            guard case .httpError(let status, let payload) = error else {
                Issue.record("Expected .httpError case, got \(error)")
                return
            }
            #expect(status == 201)
            #expect(payload == nil)
        }
    }

    // MARK: - Network error → .networkError(underlying:) thrown (Requirement 4.6)

    @Test("execute with network error throws networkError")
    func executeNetworkErrorThrowsNetworkError() async throws {
        // Use a port that nothing is listening on to trigger a connection refused error
        let config = try KeycloakConfiguration(
            serverURL: "http://127.0.0.1:1",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret",
            grantType: .clientCredentials
        )
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        // The token grant itself will fail with a network error since port 1 is unreachable.
        // This proves the execute path wraps network errors as .networkError.
        do {
            let _: TestDTO = try await client.execute(
                .GET,
                path: "http://127.0.0.1:1/admin/realms/test-realm/users",
                as: TestDTO.self
            )
            Issue.record("Expected networkError to be thrown")
        } catch let error as KeycloakError {
            guard case .networkError = error else {
                Issue.record("Expected .networkError case, got \(error)")
                return
            }
            // Correctly wrapped as .networkError
        }
    }

    // MARK: - After shutdown() → .clientShutdown thrown (Requirement 4.7)

    @Test("execute after shutdown throws clientShutdown")
    func executeAfterShutdownThrowsClientShutdown() async throws {
        let server = try await TestMockServer(
            apiResponse: MockAPIResponse(status: .ok, body: "{}")
        )
        defer { Task { try? await server.shutdown() } }

        let config = try makeConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        // Shut down the client
        try await client.shutdown()

        // execute<T> should throw .clientShutdown
        do {
            let _: TestDTO = try await client.execute(
                .GET,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users",
                as: TestDTO.self
            )
            Issue.record("Expected clientShutdown to be thrown")
        } catch let error as KeycloakError {
            guard case .clientShutdown = error else {
                Issue.record("Expected .clientShutdown, got \(error)")
                return
            }
        }

        // executeVoid should throw .clientShutdown
        do {
            try await client.executeVoid(
                .DELETE,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users/123"
            )
            Issue.record("Expected clientShutdown to be thrown")
        } catch let error as KeycloakError {
            guard case .clientShutdown = error else {
                Issue.record("Expected .clientShutdown, got \(error)")
                return
            }
        }

        // executeCreated should throw .clientShutdown
        do {
            _ = try await client.executeCreated(
                .POST,
                path: "http://127.0.0.1:\(server.port)/admin/realms/test-realm/users"
            )
            Issue.record("Expected clientShutdown to be thrown")
        } catch let error as KeycloakError {
            guard case .clientShutdown = error else {
                Issue.record("Expected .clientShutdown, got \(error)")
                return
            }
        }
    }
}
