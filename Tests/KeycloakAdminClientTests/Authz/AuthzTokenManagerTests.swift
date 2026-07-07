import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOPosix
import NIOHTTP1
import NIOConcurrencyHelpers
@testable import KeycloakAdminClient

// MARK: - JWT Test Helpers

/// Builds a minimal JWT string with a configurable `exp` claim.
/// Format: base64url(header).base64url(payload).fakesignature
private func makeTestJWT(exp: TimeInterval) -> String {
    let header = #"{"alg":"HS256","typ":"JWT"}"#
    let payload = #"{"exp":\#(Int(exp))}"#
    let headerEncoded = base64urlEncode(header)
    let payloadEncoded = base64urlEncode(payload)
    return "\(headerEncoded).\(payloadEncoded).fakesignature"
}

/// Base64URL encodes a string (no padding).
private func base64urlEncode(_ string: String) -> String {
    let data = Data(string.utf8)
    return data.base64EncodedString()
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
        .replacingOccurrences(of: "=", with: "")
}

// MARK: - Token Mock Server

/// Tracks how many token requests the mock server has received.
private final class RequestCounter: Sendable {
    private let lock = NIOLockedValueBox(0)

    var count: Int {
        lock.withLockedValue { $0 }
    }

    func increment() {
        lock.withLockedValue { $0 += 1 }
    }

    func reset() {
        lock.withLockedValue { $0 = 0 }
    }
}

/// Tracks which grant types the mock server has received.
private final class GrantTypeTracker: Sendable {
    private let lock = NIOLockedValueBox<[String]>([])

    var grantTypes: [String] {
        lock.withLockedValue { $0 }
    }

    func append(_ grantType: String) {
        lock.withLockedValue { $0.append(grantType) }
    }
}

/// A lightweight HTTP mock server for token endpoint testing.
/// Returns configurable token responses and tracks request count.
private final class TokenMockServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel
    let port: Int
    let requestCounter: RequestCounter
    let grantTypeTracker: GrantTypeTracker

    init(
        accessTokenExp: TimeInterval,
        refreshTokenExp: TimeInterval? = nil,
        refreshedAccessTokenExp: TimeInterval? = nil
    ) async throws {
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        let counter = RequestCounter()
        let tracker = GrantTypeTracker()

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(
                        TokenMockHandler(
                            accessTokenExp: accessTokenExp,
                            refreshTokenExp: refreshTokenExp,
                            refreshedAccessTokenExp: refreshedAccessTokenExp,
                            requestCounter: counter,
                            grantTypeTracker: tracker
                        )
                    )
                }
            }
            .childChannelOption(.socketOption(.so_reuseaddr), value: 1)

        let channel = try await bootstrap.bind(host: "127.0.0.1", port: 0).get()

        self.group = group
        self.channel = channel
        self.port = channel.localAddress!.port!
        self.requestCounter = counter
        self.grantTypeTracker = tracker
    }

    func shutdown() async throws {
        try await channel.close()
        try await group.shutdownGracefully()
    }
}

/// NIO channel handler that responds to token requests with configurable JWTs.
private final class TokenMockHandler: ChannelInboundHandler, RemovableChannelHandler, @unchecked Sendable {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    private let accessTokenExp: TimeInterval
    private let refreshTokenExp: TimeInterval?
    private let refreshedAccessTokenExp: TimeInterval?
    private let requestCounter: RequestCounter
    private let grantTypeTracker: GrantTypeTracker
    private var bodyBuffer: ByteBuffer?

    init(
        accessTokenExp: TimeInterval,
        refreshTokenExp: TimeInterval?,
        refreshedAccessTokenExp: TimeInterval?,
        requestCounter: RequestCounter,
        grantTypeTracker: GrantTypeTracker
    ) {
        self.accessTokenExp = accessTokenExp
        self.refreshTokenExp = refreshTokenExp
        self.refreshedAccessTokenExp = refreshedAccessTokenExp
        self.requestCounter = requestCounter
        self.grantTypeTracker = grantTypeTracker
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        switch part {
        case .head:
            bodyBuffer = context.channel.allocator.buffer(capacity: 1024)
        case .body(let buffer):
            bodyBuffer?.writeImmutableBuffer(buffer)
        case .end:
            requestCounter.increment()

            // Parse the request body to determine grant type
            var grantType = "client_credentials"
            if let bodyBuffer, let bodyString = bodyBuffer.getString(at: bodyBuffer.readerIndex, length: bodyBuffer.readableBytes) {
                let params = bodyString.split(separator: "&").map { String($0) }
                for param in params {
                    let parts = param.split(separator: "=", maxSplits: 1)
                    if parts.count == 2 && parts[0] == "grant_type" {
                        grantType = String(parts[1])
                    }
                }
            }
            grantTypeTracker.append(grantType)

            // Determine which exp to use based on whether this is a refresh request
            let expToUse: TimeInterval
            if grantType == "refresh_token", let refreshedExp = refreshedAccessTokenExp {
                expToUse = refreshedExp
            } else {
                expToUse = accessTokenExp
            }

            let accessToken = makeTestJWT(exp: expToUse)
            let refreshToken: String? = refreshTokenExp.map { makeTestJWT(exp: $0) }

            var json = """
            {
                "access_token": "\(accessToken)",
                "expires_in": 300,
                "token_type": "Bearer"
            """
            if let refreshToken {
                json += """
                ,
                    "refresh_token": "\(refreshToken)",
                    "refresh_expires_in": 1800
                """
            }
            json += "\n}"

            let buffer = context.channel.allocator.buffer(string: json)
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

// MARK: - Test Helpers

private func makeAuthzConfig(port: Int) -> AuthzClientConfiguration {
    AuthzClientConfiguration(
        authServerUrl: "http://127.0.0.1:\(port)",
        realm: "test-realm",
        clientId: "test-client",
        clientSecret: "test-secret",
        tokenMinimumTimeToLive: 0
    )
}

private func makeServerConfig(port: Int) -> ServerConfiguration {
    ServerConfiguration(
        tokenEndpoint: "http://127.0.0.1:\(port)/realms/test-realm/protocol/openid-connect/token"
    )
}

// MARK: - AuthzTokenManager Unit Tests

/// Unit tests for `AuthzTokenManager`.
///
/// _Requirements: 2.1, 2.2, 2.3_
@Suite("AuthzTokenManager")
struct AuthzTokenManagerTests {

    // MARK: - Static Token Mode

    @Test("Static token mode returns the same token every time")
    func staticTokenReturnsValue() async throws {
        let manager = AuthzTokenManager(staticToken: "my-static-token")
        let token1 = try await manager.token()
        let token2 = try await manager.token()
        let token3 = try await manager.token()

        #expect(token1 == "my-static-token")
        #expect(token2 == "my-static-token")
        #expect(token3 == "my-static-token")
    }

    @Test("Static token mode: clearTokens() is a no-op")
    func staticTokenClearTokensIsNoOp() async throws {
        let manager = AuthzTokenManager(staticToken: "persistent-token")

        await manager.clearTokens()

        let token = try await manager.token()
        #expect(token == "persistent-token")
    }

    // MARK: - Cached Token (Not Expired)

    @Test("Cached token returned when not expired")
    func cachedTokenReturnedWhenNotExpired() async throws {
        // Token expires far in the future
        let futureExp = Date().timeIntervalSince1970 + 3600

        let server = try await TokenMockServer(accessTokenExp: futureExp)
        defer { Task { try? await server.shutdown() } }

        let config = makeAuthzConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // First call should fetch a token (1 HTTP request)
        let token1 = try await manager.token()
        #expect(server.requestCounter.count == 1)

        // Second call should use cache (no additional HTTP request)
        let token2 = try await manager.token()
        #expect(server.requestCounter.count == 1)

        // Both should be the same token
        #expect(token1 == token2)
    }

    // MARK: - Refresh Flow

    @Test("Refresh flow triggered when access token expired but refresh token valid")
    func refreshFlowTriggeredWhenAccessExpiredRefreshValid() async throws {
        // Access token is already expired, refresh token is valid for 1 hour
        let pastExp = Date().timeIntervalSince1970 - 60
        let futureRefreshExp = Date().timeIntervalSince1970 + 3600
        let refreshedExp = Date().timeIntervalSince1970 + 3600

        let server = try await TokenMockServer(
            accessTokenExp: pastExp,
            refreshTokenExp: futureRefreshExp,
            refreshedAccessTokenExp: refreshedExp
        )
        defer { Task { try? await server.shutdown() } }

        let config = makeAuthzConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // First call obtains tokens
        _ = try await manager.token()
        #expect(server.requestCounter.count == 1)
        #expect(server.grantTypeTracker.grantTypes == ["client_credentials"])

        // Second call should trigger a refresh (access token is expired, refresh is valid)
        _ = try await manager.token()
        #expect(server.requestCounter.count == 2)
        #expect(server.grantTypeTracker.grantTypes.last == "refresh_token")
    }

    // MARK: - Full Re-Authentication

    @Test("Full re-authentication when both tokens expired")
    func fullReAuthWhenBothTokensExpired() async throws {
        // Both tokens are expired
        let pastExp = Date().timeIntervalSince1970 - 60
        let pastRefreshExp = Date().timeIntervalSince1970 - 30

        let server = try await TokenMockServer(
            accessTokenExp: pastExp,
            refreshTokenExp: pastRefreshExp
        )
        defer { Task { try? await server.shutdown() } }

        let config = makeAuthzConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // First call obtains tokens via client_credentials
        _ = try await manager.token()
        #expect(server.requestCounter.count == 1)
        #expect(server.grantTypeTracker.grantTypes == ["client_credentials"])

        // Second call: access expired + refresh expired → full re-auth (client_credentials again)
        _ = try await manager.token()
        #expect(server.requestCounter.count == 2)
        #expect(server.grantTypeTracker.grantTypes.last == "client_credentials")
    }

    // MARK: - clearTokens() forces re-authentication

    @Test("clearTokens() forces next call to re-authenticate")
    func clearTokensForcesReAuth() async throws {
        let futureExp = Date().timeIntervalSince1970 + 3600

        let server = try await TokenMockServer(accessTokenExp: futureExp)
        defer { Task { try? await server.shutdown() } }

        let config = makeAuthzConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // Obtain initial token
        _ = try await manager.token()
        #expect(server.requestCounter.count == 1)

        // Clear tokens
        await manager.clearTokens()

        // Next call should make a new HTTP request
        _ = try await manager.token()
        #expect(server.requestCounter.count == 2)
    }

    // MARK: - Malformed JWT

    @Test("Malformed JWT does not crash; token is still returned from response")
    func malformedJWTHandledGracefully() async throws {
        // The AuthzTokenManager's decodeJWTExpiry returns nil for malformed JWTs,
        // meaning the token won't have an expiry check fail. In the current implementation,
        // if the JWT can't be parsed, the expiry check just returns nil and the token
        // is treated as not needing refresh (decodeJWTExpiry returns nil, condition is skipped).
        // This tests that the system doesn't crash on malformed tokens.

        // We'll use a server that returns a non-JWT access token to test this scenario.
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        defer { Task { try? await group.shutdownGracefully() } }

        let server = try await MalformedTokenServer()
        defer { Task { try? await server.shutdown() } }

        let config = makeAuthzConfig(port: server.port)
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // Should succeed — malformed JWT just means expiry can't be determined
        let token = try await manager.token()
        #expect(token == "not-a-valid-jwt")
    }
}

// MARK: - Property Test: Static Token No-Refresh (Property 7)

/// Property 7: Static Token No-Refresh
/// For any `AuthzTokenManager` initialised with a static token, every call to `token()` returns
/// that exact string without making any network request, and `clearTokens()` is a no-op.
///
/// **Validates: Requirements 2.3**
@Suite("AuthzTokenManager - Property 7: Static Token No-Refresh")
struct AuthzTokenManagerStaticTokenPropertyTests {

    /// Test arguments covering diverse static token shapes:
    /// - Empty string
    /// - UUID-style token
    /// - Long JWT-like string
    /// - String with special characters (URL-unsafe, unicode, whitespace)
    static let staticTokenValues: [String] = [
        "",
        "550e8400-e29b-41d4-a716-446655440000",
        "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMiwiZXhwIjo5OTk5OTk5OTk5fQ.fakeSignatureValue_abc123-XYZ",
        "tøken/with special=chars&more+stuff 🔑"
    ]

    @Test("Static token always returns the exact value across repeated calls",
          arguments: AuthzTokenManagerStaticTokenPropertyTests.staticTokenValues)
    func staticTokenAlwaysReturnsSameValue(tokenValue: String) async throws {
        let manager = AuthzTokenManager(staticToken: tokenValue)

        // Call token() 10 times and verify each returns the exact same value
        for _ in 0..<10 {
            let result = try await manager.token()
            #expect(result == tokenValue,
                    "Expected token() to return \"\(tokenValue)\" but got \"\(result)\"")
        }
    }

    @Test("clearTokens() is a no-op for static token mode",
          arguments: AuthzTokenManagerStaticTokenPropertyTests.staticTokenValues)
    func clearTokensIsNoOpForStaticToken(tokenValue: String) async throws {
        let manager = AuthzTokenManager(staticToken: tokenValue)

        // Call token() a few times first
        for _ in 0..<3 {
            let result = try await manager.token()
            #expect(result == tokenValue)
        }

        // Call clearTokens() — should be a no-op
        await manager.clearTokens()

        // token() should still return the same value after clearTokens()
        let resultAfterClear = try await manager.token()
        #expect(resultAfterClear == tokenValue,
                "After clearTokens(), expected \"\(tokenValue)\" but got \"\(resultAfterClear)\"")

        // Call multiple more times to be thorough
        for _ in 0..<7 {
            let result = try await manager.token()
            #expect(result == tokenValue)
        }
    }
}

// MARK: - Malformed Token Server

/// A mock server that returns a malformed (non-JWT) access token.
private final class MalformedTokenServer: Sendable {
    private let group: EventLoopGroup
    private let channel: Channel
    let port: Int

    init() async throws {
        let group = MultiThreadedEventLoopGroup(numberOfThreads: 1)

        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(.backlog, value: 256)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(MalformedTokenHandler())
                }
            }
            .childChannelOption(.socketOption(.so_reuseaddr), value: 1)

        let channel = try await bootstrap.bind(host: "127.0.0.1", port: 0).get()

        self.group = group
        self.channel = channel
        self.port = channel.localAddress!.port!
    }

    func shutdown() async throws {
        try await channel.close()
        try await group.shutdownGracefully()
    }
}

/// Handler that always returns a malformed access token.
private final class MalformedTokenHandler: ChannelInboundHandler, RemovableChannelHandler, @unchecked Sendable {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        let part = unwrapInboundIn(data)

        guard case .end = part else { return }

        let json = """
        {
            "access_token": "not-a-valid-jwt",
            "expires_in": 300,
            "token_type": "Bearer"
        }
        """

        let buffer = context.channel.allocator.buffer(string: json)
        var headers = HTTPHeaders()
        headers.add(name: "Content-Type", value: "application/json")
        headers.add(name: "Content-Length", value: "\(buffer.readableBytes)")

        let head = HTTPResponseHead(version: .http1_1, status: .ok, headers: headers)
        context.write(wrapOutboundOut(.head(head)), promise: nil)
        context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
    }
}

// MARK: - Token Freshness Test Helpers

/// A test case representing a combination of tokenMinimumTimeToLive and exp offset.
private struct TokenFreshnessCase: Sendable, CustomTestStringConvertible {
    let tokenMinimumTimeToLive: Int
    let expOffset: TimeInterval  // seconds from now

    var testDescription: String {
        "TTL=\(tokenMinimumTimeToLive)s, expOffset=+\(Int(expOffset))s"
    }
}

/// All combinations of TTL values and exp offsets for the token freshness property test.
private let tokenFreshnessCases: [TokenFreshnessCase] = {
    let ttls = [0, 30, 60]
    let offsets: [TimeInterval] = [300, 3600]
    return ttls.flatMap { ttl in
        offsets.map { offset in
            TokenFreshnessCase(tokenMinimumTimeToLive: ttl, expOffset: offset)
        }
    }
}()

// MARK: - Property Test: Token Freshness (Property 2)

/// **Validates: Requirements 2.1**
///
/// Property 2: Token Freshness
/// For all calls to `token()` that return without error, the returned token satisfies
/// `decodeExp(t) - tokenMinimumTimeToLive > currentTimeSeconds()`.
@Suite("AuthzTokenManager - Property 2: Token Freshness")
struct AuthzTokenManagerTokenFreshnessPropertyTests {

    @Test("Token freshness: exp - TTL > now for all successful token() calls", arguments: tokenFreshnessCases)
    fileprivate func tokenFreshnessProperty(testCase: TokenFreshnessCase) async throws {
        let now = Date().timeIntervalSince1970
        let tokenExp = now + testCase.expOffset

        let server = try await TokenMockServer(accessTokenExp: tokenExp)
        defer { Task { try? await server.shutdown() } }

        let config = AuthzClientConfiguration(
            authServerUrl: "http://127.0.0.1:\(server.port)",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret",
            tokenMinimumTimeToLive: testCase.tokenMinimumTimeToLive
        )
        let serverConfig = makeServerConfig(port: server.port)
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        defer { Task { try? await httpClient.shutdown() } }

        let manager = AuthzTokenManager(
            configuration: config,
            serverConfiguration: serverConfig,
            httpClient: httpClient
        )

        // Call token() — should succeed since exp is well in the future
        let token = try await manager.token()

        // Decode the exp from the returned JWT
        let parts = token.split(separator: ".")
        #expect(parts.count >= 2, "Returned token should be a valid JWT with at least 2 parts")

        // Decode payload (second part)
        var base64 = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }
        let data = try #require(Data(base64Encoded: base64), "JWT payload should be valid base64")

        struct JWTPayload: Decodable {
            let exp: TimeInterval
        }
        let payload = try JSONDecoder().decode(JWTPayload.self, from: data)
        let decodedExp = payload.exp

        // Property: exp - tokenMinimumTimeToLive > now
        let currentTime = Date().timeIntervalSince1970
        let freshnessMargin = decodedExp - TimeInterval(testCase.tokenMinimumTimeToLive)

        #expect(
            freshnessMargin > currentTime,
            """
            Token freshness violated: exp (\(decodedExp)) - TTL (\(testCase.tokenMinimumTimeToLive)) = \
            \(freshnessMargin) should be > now (\(currentTime))
            """
        )
    }
}
