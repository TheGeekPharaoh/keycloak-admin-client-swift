import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOConcurrencyHelpers
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Mock Server for AuthorizationResource Tests

/// A lightweight HTTP server for testing `AuthzAuthorizationResource`.
/// Supports configurable response sequences to test retry logic.
private final class AuthzMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel

    /// Thread-safe request counter exposed for property tests.
    let requestCounter: NIOLockedValueBox<Int>

    /// The port the server is listening on.
    let port: Int

    /// Creates a mock server that returns responses in sequence.
    ///
    /// - Parameter responses: An array of (status, body) tuples. The server cycles through
    ///   them in order for each incoming request. If more requests arrive than responses,
    ///   it wraps around.
    init(responses: [(HTTPResponseStatus, String)]) async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)

        let responseList = responses
        let requestCounter = NIOLockedValueBox<Int>(0)
        self.requestCounter = requestCounter

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        AuthzMockHandler(
                            responses: responseList,
                            requestCounter: requestCounter
                        )
                    )
                }
            }
            .childChannelOption(.socketOption(.so_reuseaddr), value: 1)

        self.channel = try await bootstrap.bind(host: "127.0.0.1", port: 0).get()
        self.port = channel.localAddress!.port!
    }

    /// Returns the current request count.
    var requestCount: Int {
        requestCounter.withLockedValue { $0 }
    }

    func shutdown() async throws {
        try await channel.close()
        try await group.shutdownGracefully()
    }
}

/// NIO channel handler that returns pre-configured responses in sequence.
private final class AuthzMockHandler: ChannelInboundHandler, RemovableChannelHandler {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let responses: [(HTTPResponseStatus, String)]
    private let requestCounter: NIOLockedValueBox<Int>

    init(responses: [(HTTPResponseStatus, String)], requestCounter: NIOLockedValueBox<Int>) {
        self.responses = responses
        self.requestCounter = requestCounter
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head:
            break
        case .body:
            break
        case .end:
            let index = requestCounter.withLockedValue { counter in
                let current = counter
                counter += 1
                return current
            }

            let responseIndex = index % responses.count
            let (status, body) = responses[responseIndex]

            let buffer = context.channel.allocator.buffer(string: body)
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

// MARK: - Tests

/// Tests for `AuthzAuthorizationResource` covering success, 403 denial,
/// and 401 retry logic.
///
/// _Requirements: 3.1_
@Suite("AuthzAuthorizationResource")
struct AuthorizationResourceTests {

    /// Valid RPT response JSON returned by the mock server on success.
    private static let successResponseJSON = """
    {"access_token": "some-rpt", "upgraded": true}
    """

    /// Creates an `AuthzAuthorizationResource` configured to point at the given port.
    private func makeResource(port: Int, httpClient: HTTPClient) -> AuthzAuthorizationResource {
        let tokenManager = AuthzTokenManager(staticToken: "test-bearer-token")
        return AuthzAuthorizationResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            tokenEndpoint: "http://127.0.0.1:\(port)/token",
            clientId: "test-client"
        )
    }

    // MARK: - Successful RPT Acquisition

    @Test("authorize returns AuthorizationResponse on 200")
    func authorizeSuccessReturnsRPT() async throws {
        let server = try await AuthzMockServer(
            responses: [(.ok, Self.successResponseJSON)]
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let resource = makeResource(port: server.port, httpClient: httpClient)
        let response = try await resource.authorize()

        #expect(response.token == "some-rpt")
        #expect(response.upgraded == true)
    }

    // MARK: - 403 Throws authorizationDenied Without Retry

    @Test("authorize with 403 throws authorizationDenied immediately")
    func authorize403ThrowsAuthorizationDenied() async throws {
        let server = try await AuthzMockServer(
            responses: [(.forbidden, "{\"error\":\"access_denied\"}")]
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let resource = makeResource(port: server.port, httpClient: httpClient)

        do {
            _ = try await resource.authorize()
            Issue.record("Expected authorizationDenied error to be thrown")
        } catch let error as AuthzError {
            guard case .authorizationDenied(let status, _) = error else {
                Issue.record("Expected .authorizationDenied, got \(error)")
                return
            }
            #expect(status == 403)
        }
    }

    // MARK: - 401 Triggers Single Retry Then Succeeds

    @Test("authorize retries once on 401 and succeeds on second attempt")
    func authorize401RetriesAndSucceeds() async throws {
        // First request returns 401, second returns 200 with valid RPT
        let server = try await AuthzMockServer(
            responses: [
                (.unauthorized, "{\"error\":\"invalid_token\"}"),
                (.ok, Self.successResponseJSON)
            ]
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let resource = makeResource(port: server.port, httpClient: httpClient)
        let response = try await resource.authorize()

        #expect(response.token == "some-rpt")
        #expect(response.upgraded == true)
    }

    // MARK: - 401 on Retry Throws Error

    @Test("authorize throws error when retry also returns 401")
    func authorize401OnRetryThrowsError() async throws {
        // Both requests return 401
        let server = try await AuthzMockServer(
            responses: [
                (.unauthorized, "{\"error\":\"invalid_token\"}"),
                (.unauthorized, "{\"error\":\"invalid_token\"}")
            ]
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let resource = makeResource(port: server.port, httpClient: httpClient)

        do {
            _ = try await resource.authorize()
            Issue.record("Expected tokenAcquisitionFailed error to be thrown")
        } catch let error as AuthzError {
            guard case .tokenAcquisitionFailed = error else {
                Issue.record("Expected .tokenAcquisitionFailed, got \(error)")
                return
            }
            // Successfully received the expected error after retry exhaustion
        }
    }

    // MARK: - Property Test: Retry Bound (Property 3)

    /// **Validates: Requirements 2.2**
    ///
    /// Property 3: Retry Bound — verifies that at most one retry is performed on
    /// a 401 response. A mock server that always returns 401 must receive exactly
    /// 2 requests (original + 1 retry), and the call must propagate as
    /// `AuthzError.tokenAcquisitionFailed`.
    @Test("Property 3: retry bound — exactly 2 requests on persistent 401")
    func retryBoundProperty() async throws {
        // Mock server that always returns 401
        let server = try await AuthzMockServer(
            responses: [(.unauthorized, "{\"error\":\"invalid_token\"}")]
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let resource = makeResource(port: server.port, httpClient: httpClient)

        // Attempt the authorize call — it should fail with tokenAcquisitionFailed
        do {
            _ = try await resource.authorize()
            Issue.record("Expected tokenAcquisitionFailed error to be thrown")
        } catch let error as AuthzError {
            guard case .tokenAcquisitionFailed = error else {
                Issue.record("Expected .tokenAcquisitionFailed, got \(error)")
                return
            }
        }

        // Verify the server received exactly 2 requests (original + 1 retry)
        let count = server.requestCount
        #expect(count == 2, "Expected exactly 2 requests (original + 1 retry), but received \(count)")
    }

    // MARK: - Property Test: Audience Default (Property 4)

    /// **Validates: Requirements 3.1**
    ///
    /// Property 4: Audience Default — verifies that for any `AuthorizationRequest`
    /// with nil `audience`, the POSTed form body contains `audience = configuration.clientId`.
    @Test("Property 4: nil audience defaults to clientId in request body")
    func audienceDefaultsToClientId() async throws {
        let server = try await AuthzBodyCaptureMockServer(
            response: (.ok, Self.successResponseJSON)
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-bearer-token")
        let resource = AuthzAuthorizationResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            tokenEndpoint: "http://127.0.0.1:\(server.port)/token",
            clientId: "my-special-client"
        )

        // Call authorize with nil audience (default init)
        _ = try await resource.authorize(AuthorizationRequest())

        // Inspect captured request body
        let capturedBody = server.capturedBody
        #expect(capturedBody != nil, "Expected request body to be captured")
        #expect(capturedBody!.contains("audience=my-special-client"),
                "Expected body to contain 'audience=my-special-client', got: \(capturedBody!)")
    }

    /// **Validates: Requirements 3.1**
    ///
    /// Property 4 (non-nil case): When audience is explicitly set, it is used
    /// instead of the clientId default.
    @Test("Property 4: explicit audience overrides clientId default")
    func explicitAudienceOverridesDefault() async throws {
        let server = try await AuthzBodyCaptureMockServer(
            response: (.ok, Self.successResponseJSON)
        )
        defer { Task { try? await server.shutdown() } }

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let tokenManager = AuthzTokenManager(staticToken: "test-bearer-token")
        let resource = AuthzAuthorizationResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            tokenEndpoint: "http://127.0.0.1:\(server.port)/token",
            clientId: "my-special-client"
        )

        // Call authorize with explicit audience
        _ = try await resource.authorize(AuthorizationRequest(audience: "other-client"))

        // Inspect captured request body — should contain the explicit audience, not clientId
        let capturedBody = server.capturedBody
        #expect(capturedBody != nil, "Expected request body to be captured")
        #expect(capturedBody!.contains("audience=other-client"),
                "Expected body to contain 'audience=other-client', got: \(capturedBody!)")
        #expect(!capturedBody!.contains("audience=my-special-client"),
                "Body should NOT contain the default clientId as audience when explicit audience is set")
    }
}

// MARK: - Body-Capturing Mock Server

/// A mock HTTP server that captures the request body for inspection.
/// Used by Property 4 tests to verify audience field behavior.
private final class AuthzBodyCaptureMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel
    private let capturedBodyBox: NIOLockedValueBox<String?>

    /// The port the server is listening on.
    let port: Int

    /// The captured request body from the last request.
    var capturedBody: String? {
        capturedBodyBox.withLockedValue { $0 }
    }

    /// Creates a body-capturing mock server that returns a fixed response.
    ///
    /// - Parameter response: The (status, body) to return for every request.
    init(response: (HTTPResponseStatus, String)) async throws {
        self.group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        let bodyBox = NIOLockedValueBox<String?>(nil)
        self.capturedBodyBox = bodyBox

        let responseValue = response

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        AuthzBodyCaptureHandler(
                            response: responseValue,
                            capturedBody: bodyBox
                        )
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

/// NIO channel handler that captures the request body and returns a fixed response.
private final class AuthzBodyCaptureHandler: ChannelInboundHandler, RemovableChannelHandler {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let response: (HTTPResponseStatus, String)
    private let capturedBody: NIOLockedValueBox<String?>
    private var accumulatedBody: ByteBuffer = ByteBuffer()

    init(response: (HTTPResponseStatus, String), capturedBody: NIOLockedValueBox<String?>) {
        self.response = response
        self.capturedBody = capturedBody
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head:
            accumulatedBody.clear()
        case .body(let buffer):
            var buf = buffer
            accumulatedBody.writeBuffer(&buf)
        case .end:
            // Store the captured body
            if let bodyString = accumulatedBody.getString(
                at: accumulatedBody.readerIndex,
                length: accumulatedBody.readableBytes
            ) {
                capturedBody.withLockedValue { $0 = bodyString }
            }

            // Send the fixed response
            let (status, body) = response
            let buffer = context.channel.allocator.buffer(string: body)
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
