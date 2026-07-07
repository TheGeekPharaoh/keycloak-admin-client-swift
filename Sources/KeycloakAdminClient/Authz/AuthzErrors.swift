/// Error types for the Keycloak Authorization Client.
///
/// All error cases carry enough context to diagnose the failure without
/// having to inspect raw HTTP responses or re-parse payloads.
///
/// Conforms to both `Error` and `Sendable`, allowing errors to be thrown
/// across Swift concurrency boundaries (actor isolation, `Task`, etc.).
public enum AuthzError: Error, Sendable {

    // MARK: - Discovery

    /// UMA discovery endpoint failed or returned an invalid response.
    ///
    /// - Parameter reason: A human-readable description of why discovery failed.
    case discoveryFailed(String)

    // MARK: - Token Management

    /// Failed to parse a JWT token (e.g., malformed Base64 or missing `exp` claim).
    ///
    /// - Parameter reason: A description of the parse failure.
    case tokenParseFailed(String)

    /// Token acquisition failed (e.g., client-credentials or ROPC grant rejected).
    ///
    /// - Parameter reason: A description of why token acquisition failed.
    case tokenAcquisitionFailed(String)

    // MARK: - Authorization

    /// The server denied the authorization request.
    ///
    /// - Parameters:
    ///   - status: The HTTP status code returned by the server (typically 403).
    ///   - body: The optional response body containing error details.
    case authorizationDenied(status: Int, body: String?)

    /// Maximum retry attempts exceeded without a successful response.
    case maxRetriesExceeded

    // MARK: - HTTP Errors

    /// A non-success HTTP status was returned by the server.
    ///
    /// - Parameters:
    ///   - status: The HTTP status code.
    ///   - body: The optional response body.
    case httpError(status: Int, body: String?)

    /// The response could not be decoded or was otherwise invalid.
    ///
    /// - Parameter reason: A description of why the response is invalid.
    case invalidResponse(String)

    // MARK: - Input Validation

    /// An argument provided to the API was invalid.
    ///
    /// - Parameter reason: A description of the invalid argument.
    case invalidArgument(String)

    // MARK: - Resource

    /// A resource with the given identifier was not found.
    ///
    /// - Parameter identifier: The resource identifier that was not found.
    case resourceNotFound(String)

    // MARK: - Lifecycle

    /// The client has been shut down and can no longer accept requests.
    case clientShutdown
}
