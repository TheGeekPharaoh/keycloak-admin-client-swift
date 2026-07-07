/// Represents the UMA 2.0 discovery document response from the Keycloak server.
///
/// This struct models the JSON response returned by the
/// `.well-known/uma2-configuration` endpoint. It contains all the endpoint
/// URLs and metadata needed to interact with the Keycloak authorization services.
///
/// Decoded with `JSONDecoder` using `.convertFromSnakeCase` key decoding strategy —
/// no custom `CodingKeys` needed. Property names use camelCase which maps
/// automatically from the snake_case JSON keys.
public struct ServerConfiguration: Codable, Sendable {

    // MARK: - String fields

    /// The issuer identifier for the authorization server.
    public var issuer: String?

    /// The authorization endpoint URL.
    public var authorizationEndpoint: String?

    /// The token endpoint URL used to obtain access tokens.
    public var tokenEndpoint: String?

    /// The token introspection endpoint URL.
    public var introspectionEndpoint: String?

    /// The userinfo endpoint URL.
    public var userinfoEndpoint: String?

    /// The end session (logout) endpoint URL.
    public var endSessionEndpoint: String?

    /// The JSON Web Key Set (JWKS) URI.
    public var jwksUri: String?

    /// The UMA resource registration endpoint URL.
    public var resourceRegistrationEndpoint: String?

    /// The UMA permission endpoint URL.
    public var permissionEndpoint: String?

    /// The UMA policy endpoint URL.
    public var policyEndpoint: String?

    // MARK: - Array fields

    /// The grant types supported by the authorization server.
    public var grantTypesSupported: [String]?

    /// The response types supported by the authorization server.
    public var responseTypesSupported: [String]?

    /// The subject types supported by the authorization server.
    public var subjectTypesSupported: [String]?

    /// The scopes supported by the authorization server.
    public var scopesSupported: [String]?

    // MARK: - Initialization

    /// Creates a new `ServerConfiguration` with all fields defaulting to `nil`.
    ///
    /// - Parameters:
    ///   - issuer: The issuer identifier.
    ///   - authorizationEndpoint: The authorization endpoint URL.
    ///   - tokenEndpoint: The token endpoint URL.
    ///   - introspectionEndpoint: The token introspection endpoint URL.
    ///   - userinfoEndpoint: The userinfo endpoint URL.
    ///   - endSessionEndpoint: The end session endpoint URL.
    ///   - jwksUri: The JWKS URI.
    ///   - grantTypesSupported: The supported grant types.
    ///   - responseTypesSupported: The supported response types.
    ///   - subjectTypesSupported: The supported subject types.
    ///   - scopesSupported: The supported scopes.
    ///   - resourceRegistrationEndpoint: The resource registration endpoint URL.
    ///   - permissionEndpoint: The permission endpoint URL.
    ///   - policyEndpoint: The policy endpoint URL.
    public init(
        issuer: String? = nil,
        authorizationEndpoint: String? = nil,
        tokenEndpoint: String? = nil,
        introspectionEndpoint: String? = nil,
        userinfoEndpoint: String? = nil,
        endSessionEndpoint: String? = nil,
        jwksUri: String? = nil,
        grantTypesSupported: [String]? = nil,
        responseTypesSupported: [String]? = nil,
        subjectTypesSupported: [String]? = nil,
        scopesSupported: [String]? = nil,
        resourceRegistrationEndpoint: String? = nil,
        permissionEndpoint: String? = nil,
        policyEndpoint: String? = nil
    ) {
        self.issuer = issuer
        self.authorizationEndpoint = authorizationEndpoint
        self.tokenEndpoint = tokenEndpoint
        self.introspectionEndpoint = introspectionEndpoint
        self.userinfoEndpoint = userinfoEndpoint
        self.endSessionEndpoint = endSessionEndpoint
        self.jwksUri = jwksUri
        self.grantTypesSupported = grantTypesSupported
        self.responseTypesSupported = responseTypesSupported
        self.subjectTypesSupported = subjectTypesSupported
        self.scopesSupported = scopesSupported
        self.resourceRegistrationEndpoint = resourceRegistrationEndpoint
        self.permissionEndpoint = permissionEndpoint
        self.policyEndpoint = policyEndpoint
    }
}
