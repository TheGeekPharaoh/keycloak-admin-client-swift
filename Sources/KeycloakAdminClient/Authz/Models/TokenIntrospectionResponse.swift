/// Represents the response from RPT token introspection.
public struct TokenIntrospectionResponse: Codable, Sendable {
    /// Whether the token is active.
    public var active: Bool?

    /// The permissions granted by this token.
    public var permissions: [Permission]?

    // MARK: - Standard JWT Claims

    /// Subject claim.
    public var sub: String?

    /// Expiration time (seconds since epoch).
    public var exp: Int?

    /// Issued at time.
    public var iat: Int?

    /// JWT ID.
    public var jti: String?

    /// Issuer.
    public var iss: String?

    /// Audience.
    public var aud: String?

    public init(
        active: Bool? = nil,
        permissions: [Permission]? = nil,
        sub: String? = nil,
        exp: Int? = nil,
        iat: Int? = nil,
        jti: String? = nil,
        iss: String? = nil,
        aud: String? = nil
    ) {
        self.active = active
        self.permissions = permissions
        self.sub = sub
        self.exp = exp
        self.iat = iat
        self.jti = jti
        self.iss = iss
        self.aud = aud
    }
}
