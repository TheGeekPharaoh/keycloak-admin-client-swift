import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Manages the OAuth 2.0 token lifecycle for a Keycloak connection.
///
/// `TokenManager` handles initial token acquisition, automatic refresh before
/// expiry, and logout. It is implemented as a Swift `actor` to guarantee
/// atomic, race-free access to the cached token state under Swift 6 strict
/// concurrency.
///
/// ### Token Freshness Guarantee
/// Every call to ``validAccessToken()`` ensures the returned token has at least
/// ``minTokenValidity`` seconds of remaining lifetime. If the current token is
/// expired or close to expiry, the manager transparently refreshes or
/// re-acquires it before returning.
///
/// ### Usage
/// ```swift
/// let tokenManager = TokenManager(configuration: config, httpClient: client)
/// let token = try await tokenManager.validAccessToken()
/// // Use `token` as a Bearer token in API requests.
/// ```
public actor TokenManager {

    // MARK: - Public Properties

    /// Minimum seconds of remaining validity before a token is considered expired.
    ///
    /// Defaults to 30 seconds, matching the Java Keycloak Admin Client behavior.
    /// If `(now + minTokenValidity) >= expirationTime`, the token is refreshed.
    public var minTokenValidity: TimeInterval = 30

    /// Returns the currently cached token response, or `nil` if no token has
    /// been acquired yet (or if it has been invalidated).
    public private(set) var currentToken: AccessTokenResponse?

    // MARK: - Private State

    /// The time at which the current access token expires.
    private var expirationTime: Date?

    /// The time at which the current refresh token expires.
    private var refreshExpirationTime: Date?

    /// The connection configuration (holds token endpoint URL, credentials, etc.).
    private let configuration: KeycloakConfiguration

    /// The shared HTTP client used to make token requests.
    private let httpClient: HTTPClient

    /// JSON decoder used for all token endpoint responses.
    /// Uses a plain decoder because `AccessTokenResponse` has explicit `CodingKeys`.
    private let decoder = JSONDecoder()

    // MARK: - Initialization

    /// Creates a new `TokenManager`.
    ///
    /// - Parameters:
    ///   - configuration: The Keycloak connection configuration.
    ///   - httpClient: An `AsyncHTTPClient.HTTPClient` instance for making HTTP requests.
    public init(configuration: KeycloakConfiguration, httpClient: HTTPClient) {
        self.configuration = configuration
        self.httpClient = httpClient
    }

    // MARK: - Public Methods

    /// Returns a valid access token string, refreshing or re-granting as needed.
    ///
    /// The algorithm follows the Java `TokenManager.getAccessTokenString()` logic:
    /// 1. If no token is cached → perform a full grant.
    /// 2. If the token is expired (or will expire within `minTokenValidity`):
    ///    - If a refresh token is available and not expired → refresh.
    ///    - Otherwise → perform a full grant.
    /// 3. If the refresh fails with a 4xx → fall back to a full grant.
    ///
    /// - Returns: A non-empty access token string.
    /// - Throws: ``KeycloakError`` if the token cannot be obtained.
    public func validAccessToken() async throws -> String {
        if currentToken == nil {
            try await grantToken()
        } else if let expiration = expirationTime,
                  (Date().addingTimeInterval(minTokenValidity) >= expiration) {
            // Token is expired or about to expire
            if currentToken?.refreshToken == nil ||
               (refreshExpirationTime.map { Date().addingTimeInterval(minTokenValidity) >= $0 } ?? true) {
                // No refresh token or refresh token also expired → full grant
                try await grantToken()
            } else {
                // Attempt refresh; fall back to grant on 4xx
                do {
                    try await refreshToken()
                } catch let error as KeycloakError {
                    if case .httpError(let status, _) = error, (400...499).contains(status) {
                        try await grantToken()
                    } else {
                        throw error
                    }
                }
            }
        }

        guard let accessToken = currentToken?.accessToken else {
            throw KeycloakError.networkError(
                underlying: TokenManagerError.missingAccessToken
            )
        }
        return accessToken
    }

    /// Forces invalidation of the cached token.
    ///
    /// The next call to ``validAccessToken()`` will perform a full grant.
    /// Typically called after receiving a 401 Unauthorized response.
    public func invalidate() {
        currentToken = nil
        expirationTime = nil
        refreshExpirationTime = nil
    }

    /// Performs a logout by posting the refresh token to the logout endpoint,
    /// then clears all cached state.
    ///
    /// If no refresh token is available, only local state is cleared.
    ///
    /// - Throws: ``KeycloakError`` if the logout HTTP request fails.
    public func logout() async throws {
        if let refreshTokenValue = currentToken?.refreshToken {
            var body = "client_id=\(formEncode(configuration.clientId))"
            body += "&refresh_token=\(formEncode(refreshTokenValue))"

            if let clientSecret = configuration.clientSecret {
                body += "&client_secret=\(formEncode(clientSecret))"
            }

            var request = HTTPClientRequest(url: configuration.logoutURL)
            request.method = .POST
            request.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
            request.body = .bytes(ByteBuffer(string: body))

            do {
                let response = try await httpClient.execute(request, timeout: .seconds(30))
                let status = Int(response.status.code)
                if status < 200 || status >= 300 {
                    // Collect body for error payload
                    let responseBody = try await response.body.collect(upTo: 1024 * 1024)
                    let payload = try? decoder.decode(KeycloakErrorPayload.self, from: responseBody)
                    throw KeycloakError.httpError(status: status, payload: payload)
                }
            } catch let error as KeycloakError {
                invalidate()
                throw error
            } catch {
                invalidate()
                throw KeycloakError.networkError(underlying: error)
            }
        }

        invalidate()
    }

    // MARK: - Private Helpers

    /// Performs a full token grant using the configured grant type.
    ///
    /// Builds a form-encoded POST request to the token endpoint with parameters
    /// matching the configuration's grant type (password or client_credentials).
    private func grantToken() async throws {
        var body = "grant_type=\(formEncode(configuration.grantType.rawValue))"
        body += "&client_id=\(formEncode(configuration.clientId))"

        switch configuration.grantType {
        case .password:
            if let username = configuration.username {
                body += "&username=\(formEncode(username))"
            }
            if let password = configuration.password {
                body += "&password=\(formEncode(password))"
            }
        case .clientCredentials:
            break
        }

        if let clientSecret = configuration.clientSecret {
            body += "&client_secret=\(formEncode(clientSecret))"
        }

        if let scope = configuration.scope {
            body += "&scope=\(formEncode(scope))"
        }

        try await executeTokenRequest(body: body)
    }

    /// Refreshes the current token using the stored refresh token.
    ///
    /// Builds a form-encoded POST request with `grant_type=refresh_token`.
    private func refreshToken() async throws {
        guard let refreshTokenValue = currentToken?.refreshToken else {
            try await grantToken()
            return
        }

        var body = "grant_type=refresh_token"
        body += "&client_id=\(formEncode(configuration.clientId))"
        body += "&refresh_token=\(formEncode(refreshTokenValue))"

        if let clientSecret = configuration.clientSecret {
            body += "&client_secret=\(formEncode(clientSecret))"
        }

        try await executeTokenRequest(body: body)
    }

    /// Executes a token endpoint request with the given form-encoded body,
    /// decodes the response as `AccessTokenResponse`, and updates internal state.
    ///
    /// - Parameter body: The URL-encoded form body string.
    /// - Throws: ``KeycloakError`` on HTTP or network errors.
    private func executeTokenRequest(body: String) async throws {
        var request = HTTPClientRequest(url: configuration.tokenURL)
        request.method = .POST
        request.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
        request.body = .bytes(ByteBuffer(string: body))

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw KeycloakError.networkError(underlying: error)
        }

        let status = Int(response.status.code)
        let responseBody = try await response.body.collect(upTo: 1024 * 1024)

        guard (200...299).contains(status) else {
            let payload = try? decoder.decode(KeycloakErrorPayload.self, from: responseBody)
            throw KeycloakError.httpError(status: status, payload: payload)
        }

        let token: AccessTokenResponse
        do {
            token = try decoder.decode(AccessTokenResponse.self, from: responseBody)
        } catch {
            throw KeycloakError.decodingError(underlying: error)
        }

        let now = Date()
        currentToken = token
        expirationTime = now.addingTimeInterval(TimeInterval(token.expiresIn ?? 0))
        refreshExpirationTime = now.addingTimeInterval(TimeInterval(token.refreshExpiresIn ?? 0))
    }

    /// Percent-encodes a string for use in `application/x-www-form-urlencoded` bodies.
    ///
    /// - Parameter value: The raw string value.
    /// - Returns: The percent-encoded string safe for form bodies.
    private func formEncode(_ value: String) -> String {
        // Form encoding requires spaces as '+' and special chars percent-encoded.
        // Using .urlQueryAllowed minus characters that must be encoded in form data.
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}

// MARK: - Internal Errors

/// Internal error type used when the token manager encounters unexpected state.
enum TokenManagerError: Error, Sendable {
    /// The token response did not contain an `access_token` field.
    case missingAccessToken
}
