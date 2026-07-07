import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Obtains an RPT (Requesting Party Token) from the Keycloak token endpoint
/// using the UMA ticket grant type.
///
/// `AuthzAuthorizationResource` builds and posts the UMA authorization request,
/// attaching a bearer token from the associated `AuthzTokenManager`. On a 401
/// response it clears the cached token and retries once before propagating the error.
///
/// - Note: Named `AuthzAuthorizationResource` to distinguish from the admin-client's
///   `AuthorizationResource` which manages authorization settings on a client.
///
/// ### Usage
/// ```swift
/// let authzResource = authzClient.authorization()
/// let response = try await authzResource.authorize(AuthorizationRequest(ticket: ticket))
/// print(response.token) // The RPT
/// ```
public struct AuthzAuthorizationResource: Sendable {

    // MARK: - Dependencies

    /// Token manager for obtaining bearer tokens.
    private let tokenManager: AuthzTokenManager

    /// Shared HTTP client for making requests.
    private let httpClient: HTTPClient

    /// The token endpoint URL from the server configuration.
    private let tokenEndpoint: String

    /// The client ID, used as the default audience when none is specified.
    private let clientId: String

    // MARK: - Initialization

    /// Creates a new `AuthorizationResource`.
    ///
    /// - Parameters:
    ///   - tokenManager: The token manager providing bearer tokens for requests.
    ///   - httpClient: The HTTP client used to execute requests.
    ///   - tokenEndpoint: The token endpoint URL from the server configuration.
    ///   - clientId: The client ID from the configuration (used as default audience).
    public init(
        tokenManager: AuthzTokenManager,
        httpClient: HTTPClient,
        tokenEndpoint: String,
        clientId: String
    ) {
        self.tokenManager = tokenManager
        self.httpClient = httpClient
        self.tokenEndpoint = tokenEndpoint
        self.clientId = clientId
    }

    // MARK: - Public Methods

    /// Requests an RPT from the Keycloak token endpoint using the UMA grant type.
    ///
    /// Builds a form body from the `AuthorizationRequest` fields, attaches a bearer
    /// token, and posts to the token endpoint. On 401, clears the token cache and
    /// retries once. On 403, throws `AuthzError.authorizationDenied`.
    ///
    /// - Parameter request: The authorization request parameters. Defaults to an
    ///   empty request (audience defaults to `clientId`).
    /// - Returns: The authorization response containing the RPT.
    /// - Throws: `AuthzError` on failure.
    public func authorize(_ request: AuthorizationRequest = AuthorizationRequest()) async throws -> AuthorizationResponse {
        try await invoke(request, responseMode: nil)
    }

    /// Requests permissions from the Keycloak token endpoint.
    ///
    /// Same as ``authorize(_:)`` but adds `response_mode=permissions` to the
    /// request body, causing the server to return decoded permissions instead of an RPT.
    ///
    /// - Parameter request: The authorization request parameters.
    /// - Returns: An array of granted permissions.
    /// - Throws: `AuthzError` on failure.
    public func getPermissions(_ request: AuthorizationRequest) async throws -> [Permission] {
        try await invoke(request, responseMode: "permissions")
    }

    // MARK: - Private Helpers

    /// Core request logic supporting both `authorize` and `getPermissions` flows.
    ///
    /// - Parameters:
    ///   - request: The authorization request.
    ///   - responseMode: If non-nil, added as the `response_mode` form field.
    /// - Returns: The decoded response of type `T`.
    /// - Throws: `AuthzError` on failure.
    private func invoke<T: Decodable & Sendable>(
        _ request: AuthorizationRequest,
        responseMode: String?
    ) async throws -> T {
        var mutableRequest = request

        // Default audience to clientId when nil
        if mutableRequest.audience == nil {
            mutableRequest.audience = clientId
        }

        let maxAttempts = 2

        for attempt in 0..<maxAttempts {
            // Get bearer token
            let bearerToken = try await tokenManager.token()

            // Build form body
            let body = buildFormBody(mutableRequest, responseMode: responseMode)

            // Build HTTP request
            var httpRequest = HTTPClientRequest(url: tokenEndpoint)
            httpRequest.method = .POST
            httpRequest.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
            httpRequest.headers.add(name: "Authorization", value: "Bearer \(bearerToken)")
            httpRequest.body = .bytes(ByteBuffer(string: body))

            // Execute request
            let response: HTTPClientResponse
            do {
                response = try await httpClient.execute(httpRequest, timeout: .seconds(30))
            } catch {
                if attempt == 0 {
                    await tokenManager.clearTokens()
                    continue
                }
                throw AuthzError.tokenAcquisitionFailed("Network error: \(error.localizedDescription)")
            }

            let statusCode = Int(response.status.code)

            // Collect response body
            let responseBody: ByteBuffer
            do {
                responseBody = try await response.body.collect(upTo: 1024 * 1024)
            } catch {
                throw AuthzError.invalidResponse("Failed to read response body: \(error.localizedDescription)")
            }

            let bodyString = responseBody.getString(
                at: responseBody.readerIndex,
                length: responseBody.readableBytes
            )

            switch statusCode {
            case 200...299:
                let decoder = JSONDecoder()
                do {
                    return try decoder.decode(T.self, from: responseBody)
                } catch {
                    throw AuthzError.invalidResponse("Failed to decode response: \(error.localizedDescription)")
                }

            case 401:
                if attempt == 0 {
                    // Clear tokens and retry once
                    await tokenManager.clearTokens()
                    continue
                }
                throw AuthzError.tokenAcquisitionFailed("Unauthorized after retry (401)")

            case 403:
                throw AuthzError.authorizationDenied(status: statusCode, body: bodyString)

            default:
                throw AuthzError.httpError(status: statusCode, body: bodyString)
            }
        }

        throw AuthzError.maxRetriesExceeded
    }

    /// Builds a URL-encoded form body from an `AuthorizationRequest`.
    ///
    /// - Parameters:
    ///   - request: The authorization request containing the fields to encode.
    ///   - responseMode: Optional response mode to include (e.g., "permissions").
    /// - Returns: The URL-encoded form body string.
    private func buildFormBody(_ request: AuthorizationRequest, responseMode: String?) -> String {
        var params: [(String, String)] = []

        // Required grant type
        params.append(("grant_type", "urn:ietf:params:oauth:grant-type:uma-ticket"))

        // Audience (always present at this point — defaulted to clientId)
        if let audience = request.audience {
            params.append(("audience", audience))
        }

        // Optional fields
        if let ticket = request.ticket {
            params.append(("ticket", ticket))
        }
        if let scope = request.scope {
            params.append(("scope", scope))
        }
        if let claimToken = request.claimToken {
            params.append(("claim_token", claimToken))
        }
        if let claimTokenFormat = request.claimTokenFormat {
            params.append(("claim_token_format", claimTokenFormat))
        }
        if let pct = request.pct {
            params.append(("pct", pct))
        }
        if let rpt = request.rpt {
            params.append(("rpt", rpt))
        }
        if let subjectToken = request.subjectToken {
            params.append(("subject_token", subjectToken))
        }

        // Response mode (used by getPermissions)
        if let responseMode {
            params.append(("response_mode", responseMode))
        }

        return params
            .map { "\(formEncode($0.0))=\(formEncode($0.1))" }
            .joined(separator: "&")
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
