/// Errors thrown by the Keycloak Admin Client.
///
/// All error cases carry enough context to diagnose the failure without
/// having to inspect raw HTTP responses or re-parse payloads.

// MARK: - KeycloakError

/// Represents all error conditions that can be thrown by `KeycloakClient`
/// and related types.
///
/// Conforming to `Sendable` allows errors to be freely passed across
/// Swift concurrency boundaries (actor isolation, `Task`, etc.).
public enum KeycloakError: Error, Sendable {

    /// The server responded with a non-2xx HTTP status code.
    ///
    /// - Parameters:
    ///   - status: The HTTP status code returned by Keycloak (e.g. `400`, `404`, `500`).
    ///   - payload: The decoded `KeycloakErrorPayload` when the response body contains
    ///     a recognisable Keycloak error JSON object, or `nil` if the body was absent
    ///     or could not be decoded.
    case httpError(status: Int, payload: KeycloakErrorPayload?)

    /// A value supplied to the client configuration is invalid or self-contradictory.
    ///
    /// - Parameter message: A human-readable description of the configuration problem
    ///   (e.g. `"username and password are required for the password grant type"`).
    case invalidConfiguration(String)

    /// A response body could not be decoded into the expected Swift type.
    ///
    /// - Parameter underlying: The original decoding error thrown by `JSONDecoder`.
    case decodingError(underlying: any Error)

    /// A low-level network or transport error occurred while executing the request.
    ///
    /// - Parameter underlying: The original error from `AsyncHTTPClient` / SwiftNIO.
    case networkError(underlying: any Error)

    /// An operation was attempted after the `KeycloakClient` has been shut down.
    ///
    /// Call `KeycloakClient.init(configuration:)` (or provide an external
    /// `HTTPClient`) to create a new instance.
    case clientShutdown

    /// The request was rejected with HTTP 401 Unauthorized.
    ///
    /// The client automatically invalidates any cached access token when this
    /// error is thrown. Re-attempting the operation will trigger a fresh token
    /// acquisition.
    case unauthorized
}

// MARK: - CustomStringConvertible

extension KeycloakError: CustomStringConvertible {

    /// A human-readable summary of the error suitable for logging and debugging.
    public var description: String {
        switch self {
        case .httpError(let status, let payload):
            if let payload {
                let parts: [String] = [
                    payload.error.map { "error=\($0)" },
                    payload.errorMessage.map { "errorMessage=\($0)" },
                    payload.errorDescription.map { "errorDescription=\($0)" },
                ].compactMap { $0 }
                let detail = parts.isEmpty ? "" : " (\(parts.joined(separator: ", ")))"
                return "KeycloakError.httpError: HTTP \(status)\(detail)"
            }
            return "KeycloakError.httpError: HTTP \(status)"

        case .invalidConfiguration(let message):
            return "KeycloakError.invalidConfiguration: \(message)"

        case .decodingError(let underlying):
            return "KeycloakError.decodingError: \(underlying)"

        case .networkError(let underlying):
            return "KeycloakError.networkError: \(underlying)"

        case .clientShutdown:
            return "KeycloakError.clientShutdown: the client has already been shut down"

        case .unauthorized:
            return "KeycloakError.unauthorized: HTTP 401 – access token was invalid or expired"
        }
    }
}

// MARK: - KeycloakErrorPayload

/// The JSON error object returned by Keycloak in non-2xx responses.
///
/// Keycloak uses different field names depending on the endpoint and error
/// type; all three optional properties are captured here. A `JSONDecoder`
/// configured with `.convertFromSnakeCase` will map `error_description` to
/// `errorDescription` automatically.
///
/// Example JSON bodies:
/// ```json
/// {"error":"invalid_grant","error_description":"Invalid credentials"}
/// {"error":"invalid_client","errorMessage":"Client not found"}
/// ```
public struct KeycloakErrorPayload: Codable, Sendable {

    /// A short machine-readable error code (e.g. `"invalid_grant"`,
    /// `"unauthorized_client"`).
    public let error: String?

    /// A human-readable message describing the error, used by some Keycloak
    /// endpoints (Admin REST API style).
    public let errorMessage: String?

    /// A human-readable description of the error, used by the token endpoint
    /// (OAuth 2.0 / OpenID Connect style, mapped from `error_description`).
    public let errorDescription: String?

    /// Memberwise initialiser.
    ///
    /// - Parameters:
    ///   - error: Short error code.
    ///   - errorMessage: Human-readable admin-style error message.
    ///   - errorDescription: Human-readable OAuth-style error description.
    public init(
        error: String? = nil,
        errorMessage: String? = nil,
        errorDescription: String? = nil
    ) {
        self.error = error
        self.errorMessage = errorMessage
        self.errorDescription = errorDescription
    }
}
