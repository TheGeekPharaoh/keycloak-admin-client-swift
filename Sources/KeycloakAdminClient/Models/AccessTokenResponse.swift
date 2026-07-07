/// OAuth 2.0 Access Token Response.
///
/// Maps to Java's `AccessTokenResponse`. Contains the full set of fields
/// returned by the Keycloak token endpoint for all supported grant types.
///
/// ### JSON Mapping
/// Most properties map from snake_case JSON keys via a plain `JSONDecoder()`
/// using explicit `CodingKeys`. The `notBeforePolicy` field maps from the
/// hyphenated key `"not-before-policy"` which cannot be derived automatically
/// by any standard key decoding strategy.
///
/// ### Example JSON
/// ```json
/// {
///   "access_token": "eyJhbGciOi...",
///   "expires_in": 300,
///   "refresh_expires_in": 1800,
///   "refresh_token": "eyJhbGciOi...",
///   "token_type": "Bearer",
///   "not-before-policy": 0,
///   "session_state": "abc-123",
///   "scope": "openid profile email"
/// }
/// ```
public struct AccessTokenResponse: Codable, Sendable {

    /// The access token string issued by the authorization server.
    public var accessToken: String?

    /// The lifetime in seconds of the access token.
    public var expiresIn: Int?

    /// The lifetime in seconds of the refresh token.
    public var refreshExpiresIn: Int?

    /// The refresh token, used to obtain new access tokens.
    public var refreshToken: String?

    /// The type of the token issued (typically `"Bearer"`).
    public var tokenType: String?

    /// The ID token (present when `openid` scope is requested).
    public var idToken: String?

    /// Keycloak-specific policy timestamp. Tokens issued before this
    /// time are considered invalid. Maps from `"not-before-policy"`.
    public var notBeforePolicy: Int?

    /// The session state identifier.
    public var sessionState: String?

    /// The scope of the access token.
    public var scope: String?

    /// An error code returned by the token endpoint on failure.
    public var error: String?

    /// A human-readable description of the error.
    public var errorDescription: String?

    /// A URI identifying a human-readable web page with error information.
    public var errorUri: String?

    // MARK: - CodingKeys

    enum CodingKeys: String, CodingKey {
        case accessToken      = "access_token"
        case expiresIn        = "expires_in"
        case refreshExpiresIn = "refresh_expires_in"
        case refreshToken     = "refresh_token"
        case tokenType        = "token_type"
        case idToken          = "id_token"
        case notBeforePolicy  = "not-before-policy"
        case sessionState     = "session_state"
        case scope
        case error
        case errorDescription = "error_description"
        case errorUri         = "error_uri"
    }

    // MARK: - Initializer

    /// Memberwise initializer.
    public init(
        accessToken: String? = nil,
        expiresIn: Int? = nil,
        refreshExpiresIn: Int? = nil,
        refreshToken: String? = nil,
        tokenType: String? = nil,
        idToken: String? = nil,
        notBeforePolicy: Int? = nil,
        sessionState: String? = nil,
        scope: String? = nil,
        error: String? = nil,
        errorDescription: String? = nil,
        errorUri: String? = nil
    ) {
        self.accessToken = accessToken
        self.expiresIn = expiresIn
        self.refreshExpiresIn = refreshExpiresIn
        self.refreshToken = refreshToken
        self.tokenType = tokenType
        self.idToken = idToken
        self.notBeforePolicy = notBeforePolicy
        self.sessionState = sessionState
        self.scope = scope
        self.error = error
        self.errorDescription = errorDescription
        self.errorUri = errorUri
    }
}
