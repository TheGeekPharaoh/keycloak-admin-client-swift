import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Manages the OAuth 2.0 token lifecycle for the Keycloak Authorization Client.
///
/// `AuthzTokenManager` supports three credential modes:
/// - **Client credentials**: Uses `client_id` and `client_secret` to obtain tokens.
/// - **ROPC (Resource Owner Password Credentials)**: Uses username/password with optional scope.
/// - **Static token**: Returns a pre-supplied token with no refresh capability.
///
/// The actor decodes the JWT `exp` claim to determine token freshness, refreshing
/// or re-authenticating transparently before returning an expired token.
///
/// ### Usage
/// ```swift
/// let manager = AuthzTokenManager(
///     configuration: config,
///     serverConfiguration: serverConfig,
///     httpClient: client
/// )
/// let token = try await manager.token()
/// ```
public actor AuthzTokenManager {

    // MARK: - Mode

    /// The credential mode used by this token manager instance.
    private enum Mode: Sendable {
        case clientCredentials
        case ropc(userName: String, password: String, scope: String?)
        case staticToken(String)
    }

    // MARK: - Private State

    private let mode: Mode
    private let configuration: AuthzClientConfiguration?
    private let serverConfiguration: ServerConfiguration?
    private let httpClient: HTTPClient?

    /// The most recently obtained token response.
    private var currentToken: AccessTokenResponse?

    /// JSON decoder for token endpoint responses.
    private let decoder = JSONDecoder()

    // MARK: - Initialization

    /// Creates a token manager using the client-credentials grant.
    ///
    /// - Parameters:
    ///   - configuration: The authorization client configuration.
    ///   - serverConfiguration: The UMA/OIDC server configuration containing the token endpoint.
    ///   - httpClient: The shared HTTP client for making requests.
    public init(
        configuration: AuthzClientConfiguration,
        serverConfiguration: ServerConfiguration,
        httpClient: HTTPClient
    ) {
        self.mode = .clientCredentials
        self.configuration = configuration
        self.serverConfiguration = serverConfiguration
        self.httpClient = httpClient
    }

    /// Creates a token manager using the Resource Owner Password Credentials (ROPC) grant.
    ///
    /// - Parameters:
    ///   - configuration: The authorization client configuration.
    ///   - serverConfiguration: The UMA/OIDC server configuration containing the token endpoint.
    ///   - httpClient: The shared HTTP client for making requests.
    ///   - userName: The resource owner's username.
    ///   - password: The resource owner's password.
    ///   - scope: Optional OAuth scope to request.
    public init(
        configuration: AuthzClientConfiguration,
        serverConfiguration: ServerConfiguration,
        httpClient: HTTPClient,
        userName: String,
        password: String,
        scope: String? = nil
    ) {
        self.mode = .ropc(userName: userName, password: password, scope: scope)
        self.configuration = configuration
        self.serverConfiguration = serverConfiguration
        self.httpClient = httpClient
    }

    /// Creates a token manager that always returns a pre-supplied static token.
    ///
    /// No HTTP requests are made; `clearTokens()` has no effect on the returned value.
    ///
    /// - Parameter staticToken: The access token string to return.
    public init(staticToken: String) {
        self.mode = .staticToken(staticToken)
        self.configuration = nil
        self.serverConfiguration = nil
        self.httpClient = nil
    }

    // MARK: - Public Methods

    /// Returns a valid access token string, refreshing or re-authenticating as needed.
    ///
    /// The algorithm:
    /// 1. Static mode → return the static token immediately.
    /// 2. No cached token → call `obtainTokens()`.
    /// 3. Access token expired (JWT `exp` - `tokenMinimumTimeToLive` < now):
    ///    - If a refresh token exists and is not expired → call `refreshAccessToken()`.
    ///    - Otherwise → call `obtainTokens()`.
    /// 4. Return the cached access token.
    ///
    /// - Returns: A non-empty access token string.
    /// - Throws: `AuthzError` if the token cannot be obtained or parsed.
    public func token() async throws -> String {
        switch mode {
        case .staticToken(let token):
            return token

        case .clientCredentials, .ropc:
            if currentToken == nil {
                try await obtainTokens()
            } else if let accessToken = currentToken?.accessToken {
                let now = Date().timeIntervalSince1970
                let minTTL = TimeInterval(configuration?.tokenMinimumTimeToLive ?? 0)

                if let expiry = decodeJWTExpiry(accessToken), (expiry - minTTL) < now {
                    // Access token is expired or about to expire
                    if let refreshTokenValue = currentToken?.refreshToken,
                       let refreshExpiry = decodeJWTExpiry(refreshTokenValue),
                       refreshExpiry > now {
                        // Refresh token still valid
                        try await refreshAccessToken(refreshTokenValue)
                    } else {
                        // No refresh token or refresh token expired
                        try await obtainTokens()
                    }
                }
            } else {
                // currentToken exists but has no accessToken
                try await obtainTokens()
            }

            guard let accessToken = currentToken?.accessToken else {
                throw AuthzError.tokenAcquisitionFailed("Token response did not contain an access token")
            }
            return accessToken
        }
    }

    /// Clears all cached token state.
    ///
    /// The next call to ``token()`` will perform a full token acquisition.
    public func clearTokens() {
        currentToken = nil
    }

    // MARK: - Private Helpers

    /// Decodes the `exp` (expiration) claim from a JWT token string.
    ///
    /// Splits the JWT into its three dot-separated parts, Base64-decodes the
    /// payload (second part), and extracts the `exp` field as a Unix timestamp.
    ///
    /// - Parameter token: The JWT string.
    /// - Returns: The expiration time as a Unix timestamp (`TimeInterval`), or `nil` if parsing fails.
    private func decodeJWTExpiry(_ token: String) -> TimeInterval? {
        let parts = token.split(separator: ".")
        guard parts.count >= 2 else { return nil }

        // JWT Base64URL → standard Base64
        var base64 = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")

        // Pad to multiple of 4
        let remainder = base64.count % 4
        if remainder > 0 {
            base64 += String(repeating: "=", count: 4 - remainder)
        }

        guard let data = Data(base64Encoded: base64) else { return nil }

        // Decode as a minimal JSON structure to get "exp"
        struct JWTPayload: Decodable {
            let exp: TimeInterval?
        }

        guard let payload = try? JSONDecoder().decode(JWTPayload.self, from: data) else {
            return nil
        }

        return payload.exp
    }

    /// Obtains tokens by performing a full grant request to the token endpoint.
    ///
    /// Uses client-credentials or ROPC grant depending on the mode.
    ///
    /// - Throws: `AuthzError` if the request fails or the response cannot be decoded.
    private func obtainTokens() async throws {
        guard let configuration, let serverConfiguration, let httpClient else {
            throw AuthzError.tokenAcquisitionFailed("Token manager not configured for HTTP requests")
        }

        guard let tokenEndpoint = serverConfiguration.tokenEndpoint else {
            throw AuthzError.tokenAcquisitionFailed("Server configuration missing token endpoint")
        }

        var body = "client_id=\(formEncode(configuration.clientId))"

        if let clientSecret = configuration.clientSecret {
            body += "&client_secret=\(formEncode(clientSecret))"
        }

        switch mode {
        case .clientCredentials:
            body += "&grant_type=client_credentials"

        case .ropc(let userName, let password, let scope):
            body += "&grant_type=password"
            body += "&username=\(formEncode(userName))"
            body += "&password=\(formEncode(password))"
            if let scope {
                body += "&scope=\(formEncode(scope))"
            }

        case .staticToken:
            return
        }

        try await executeTokenRequest(endpoint: tokenEndpoint, body: body, httpClient: httpClient)
    }

    /// Refreshes the access token using a refresh token.
    ///
    /// On 4xx failure, falls back to a full `obtainTokens()` call.
    ///
    /// - Parameter refreshToken: The refresh token string.
    /// - Throws: `AuthzError` if both refresh and fallback fail.
    private func refreshAccessToken(_ refreshToken: String) async throws {
        guard let configuration, let serverConfiguration, let httpClient else {
            throw AuthzError.tokenAcquisitionFailed("Token manager not configured for HTTP requests")
        }

        guard let tokenEndpoint = serverConfiguration.tokenEndpoint else {
            throw AuthzError.tokenAcquisitionFailed("Server configuration missing token endpoint")
        }

        var body = "grant_type=refresh_token"
        body += "&client_id=\(formEncode(configuration.clientId))"
        body += "&refresh_token=\(formEncode(refreshToken))"

        if let clientSecret = configuration.clientSecret {
            body += "&client_secret=\(formEncode(clientSecret))"
        }

        do {
            try await executeTokenRequest(endpoint: tokenEndpoint, body: body, httpClient: httpClient)
        } catch let error as AuthzError {
            if case .httpError(let status, _) = error, (400...499).contains(status) {
                // Refresh token rejected — fall back to full grant
                try await obtainTokens()
            } else {
                throw error
            }
        }
    }

    /// Executes a form-encoded POST request to the token endpoint and updates cached state.
    ///
    /// - Parameters:
    ///   - endpoint: The token endpoint URL.
    ///   - body: The URL-encoded form body string.
    ///   - httpClient: The HTTP client to use.
    /// - Throws: `AuthzError` on HTTP or decoding errors.
    private func executeTokenRequest(endpoint: String, body: String, httpClient: HTTPClient) async throws {
        var request = HTTPClientRequest(url: endpoint)
        request.method = .POST
        request.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
        request.body = .bytes(ByteBuffer(string: body))

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw AuthzError.tokenAcquisitionFailed("Network error: \(error.localizedDescription)")
        }

        let status = Int(response.status.code)
        let responseBody: ByteBuffer
        do {
            responseBody = try await response.body.collect(upTo: 1024 * 1024)
        } catch {
            throw AuthzError.tokenAcquisitionFailed("Failed to read response body: \(error.localizedDescription)")
        }

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        let token: AccessTokenResponse
        do {
            token = try decoder.decode(AccessTokenResponse.self, from: responseBody)
        } catch {
            throw AuthzError.invalidResponse("Failed to decode token response: \(error.localizedDescription)")
        }

        currentToken = token
    }

    /// Percent-encodes a string for use in `application/x-www-form-urlencoded` bodies.
    ///
    /// - Parameter value: The raw string value.
    /// - Returns: The percent-encoded string safe for form bodies.
    private func formEncode(_ value: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}
