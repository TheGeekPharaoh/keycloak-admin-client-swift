import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOConcurrencyHelpers
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Capturing Mock HTTP Server

/// A lightweight HTTP server that captures incoming request headers and returns
/// configurable responses. Used to verify Bearer token injection by inspecting
/// the `Authorization` header on outgoing requests from `KeycloakClient`.
private final class CapturingMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel
    private let _capturedHeaders: NIOLockedValueBox<[HTTPHeaders]>

    /// The port the server is listening on.
    let port: Int

    /// All request headers captured by the server (one entry per request).
    var capturedHeaders: [HTTPHeaders] {
        _capturedHeaders.withLockedValue { $0 }
    }

    /// The fixed token value returned by the mock token endpoint.
    static let mockToken = "test-bearer-token-xyz789"

    /// Token response JSON returned for token endpoint calls.
    static let tokenResponseJSON = """
    {
        "access_token": "\(mockToken)",
        "expires_in": 300,
        "refresh_expires_in": 1800,
        "refresh_token": "mock-refresh-token",
        "token_type": "Bearer",
        "not-before-policy": 0,
        "session_state": "mock-session",
        "scope": "openid profile"
    }
    """

    init() async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        self._capturedHeaders = NIOLockedValueBox([])

        let capturedHeaders = self._capturedHeaders

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        CapturingHandler(capturedHeaders: capturedHeaders)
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

/// NIO channel handler that captures all incoming request headers and responds
/// with appropriate canned responses (token endpoint returns a valid token,
/// all other endpoints return 200 with an empty JSON object).
private final class CapturingHandler: ChannelInboundHandler, RemovableChannelHandler {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let capturedHeaders: NIOLockedValueBox<[HTTPHeaders]>
    private var currentURI: String = ""
    private var currentHeaders: HTTPHeaders = HTTPHeaders()

    init(capturedHeaders: NIOLockedValueBox<[HTTPHeaders]>) {
        self.capturedHeaders = capturedHeaders
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head(let head):
            currentURI = head.uri
            currentHeaders = head.headers

        case .body:
            break

        case .end:
            // Record headers for this request
            capturedHeaders.withLockedValue { $0.append(currentHeaders) }

            // Determine response based on URI
            let responseBody: String
            if currentURI.contains("/protocol/openid-connect/token") {
                responseBody = CapturingMockServer.tokenResponseJSON
            } else {
                responseBody = "{}"
            }

            let buffer = context.channel.allocator.buffer(string: responseBody)
            var headers = HTTPHeaders()
            headers.add(name: "Content-Type", value: "application/json")
            headers.add(name: "Content-Length", value: "\(buffer.readableBytes)")

            let head = HTTPResponseHead(version: .http1_1, status: .ok, headers: headers)
            context.write(wrapOutboundOut(.head(head)), promise: nil)
            context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
            context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
        }
    }
}

// MARK: - Request Scenarios

/// Different request scenarios to verify Bearer token injection across
/// various HTTP methods and resource paths.
struct BearerTokenRequestScenario: Sendable, CustomTestStringConvertible {
    let method: HTTPMethod
    let pathSuffix: String
    let description: String

    var testDescription: String { description }
}

// MARK: - Property Test: Bearer Token Injection

/// **Validates: Requirements 4.1**
///
/// Property 8: Bearer Token Injection —
/// For any request passed to `execute` methods, the outgoing `HTTPClientRequest`
/// carries an `Authorization: Bearer <token>` header. Verified using a mock
/// transport (embedded HTTP server) that captures the request.
@Suite("Property 8: Bearer Token Injection")
struct BearerTokenInjectionPropertyTests {

    /// Test scenarios representing different request types that should all
    /// carry the Bearer token header.
    static let scenarios: [BearerTokenRequestScenario] = [
        BearerTokenRequestScenario(method: .GET, pathSuffix: "/admin/realms", description: "GET realms list"),
        BearerTokenRequestScenario(method: .GET, pathSuffix: "/admin/realms/master/users", description: "GET users"),
        BearerTokenRequestScenario(method: .POST, pathSuffix: "/admin/realms/master/users", description: "POST create user"),
        BearerTokenRequestScenario(method: .PUT, pathSuffix: "/admin/realms/master/users/abc-123", description: "PUT update user"),
        BearerTokenRequestScenario(method: .DELETE, pathSuffix: "/admin/realms/master/users/xyz-456", description: "DELETE user"),
        BearerTokenRequestScenario(method: .GET, pathSuffix: "/admin/realms/test-realm/clients", description: "GET clients"),
        BearerTokenRequestScenario(method: .GET, pathSuffix: "/admin/realms/master/groups", description: "GET groups"),
        BearerTokenRequestScenario(method: .POST, pathSuffix: "/admin/realms/master/roles", description: "POST create role"),
    ]

    /// **Validates: Requirements 4.1**
    ///
    /// For any request passed to `execute(_:)`, assert the outgoing
    /// `HTTPClientRequest` carries `Authorization: Bearer <token>` using a
    /// mock transport that captures the request.
    @Test("execute injects Bearer token for all request types",
          arguments: scenarios)
    func bearerTokenInjected(scenario: BearerTokenRequestScenario) async throws {
        // Start capturing mock server
        let server = try await CapturingMockServer()

        // Create configuration pointing to mock server
        let config = try KeycloakConfiguration(
            serverURL: "http://127.0.0.1:\(server.port)",
            realm: "master",
            clientId: "admin-cli",
            clientSecret: "test-secret",
            grantType: .clientCredentials
        )

        // Create the client with a real HTTPClient
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        let client = KeycloakClient(configuration: config, httpClient: httpClient)

        // Execute a request — this will first call the token endpoint, then the API endpoint
        let path = "http://127.0.0.1:\(server.port)\(scenario.pathSuffix)"

        struct EmptyResponse: Decodable, Sendable {}

        let _: EmptyResponse = try await client.execute(
            scenario.method,
            path: path,
            as: EmptyResponse.self
        )

        // The server should have captured at least 2 requests:
        // 1. Token endpoint (POST to /realms/master/protocol/openid-connect/token)
        // 2. The actual API request
        let allHeaders = server.capturedHeaders
        #expect(allHeaders.count >= 2, "Expected at least 2 requests (token + API), got \(allHeaders.count)")

        // The last captured request should be the API call (not the token call)
        // Verify it has the correct Authorization header
        let apiRequestHeaders = allHeaders.last!
        let authHeader = apiRequestHeaders.first(name: "Authorization")

        #expect(authHeader != nil, "Authorization header missing from API request")
        #expect(
            authHeader == "Bearer \(CapturingMockServer.mockToken)",
            "Expected 'Bearer \(CapturingMockServer.mockToken)' but got '\(authHeader ?? "nil")'"
        )

        try await server.shutdown()
        try await httpClient.shutdown()
    }
}
