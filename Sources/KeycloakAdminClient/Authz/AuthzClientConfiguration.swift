/// Configuration for the Keycloak Authorization Client.
///
/// Holds all client identity and credential data needed to authenticate with Keycloak.
public struct AuthzClientConfiguration: Sendable {
    /// Base URL of the Keycloak auth server (e.g., `https://keycloak.example.com`).
    public let authServerUrl: String

    /// The realm name.
    public let realm: String

    /// The OAuth 2.0 client ID.
    public let clientId: String

    /// The client secret (nil for public clients).
    public let clientSecret: String?

    /// Minimum remaining token lifetime in seconds before a refresh is triggered.
    /// Defaults to `0` (refresh only when expired).
    public let tokenMinimumTimeToLive: Int

    public init(
        authServerUrl: String,
        realm: String,
        clientId: String,
        clientSecret: String? = nil,
        tokenMinimumTimeToLive: Int = 0
    ) {
        self.authServerUrl = authServerUrl
        self.realm = realm
        self.clientId = clientId
        self.clientSecret = clientSecret
        self.tokenMinimumTimeToLive = tokenMinimumTimeToLive
    }
}
