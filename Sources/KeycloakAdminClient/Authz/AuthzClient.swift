import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// The main entry point for the Keycloak Authorization Client.
///
/// `AuthzClient` owns the `HTTPClient` lifecycle, performs UMA 2.0 discovery at
/// initialization, and vends `ProtectionResource` and `AuthzAuthorizationResource`
/// instances bound to the shared HTTP client and cached server configuration.
///
/// ### Usage
/// ```swift
/// let config = AuthzClientConfiguration(
///     authServerUrl: "https://keycloak.example.com",
///     realm: "my-realm",
///     clientId: "my-client",
///     clientSecret: "my-secret"
/// )
/// let client = try await AuthzClient(configuration: config)
///
/// // Use the protection API
/// let protection = client.protection()
/// let resources = protection.resource()
///
/// // Use the authorization API
/// let authz = client.authorization()
/// let response = try await authz.authorize()
///
/// // Clean up when done
/// try await client.shutdown()
/// ```
public actor AuthzClient {

    // MARK: - Public Properties

    /// The UMA server configuration obtained during discovery.
    public let serverConfiguration: ServerConfiguration

    /// The client configuration used to initialize this client.
    public let configuration: AuthzClientConfiguration

    // MARK: - Private State

    /// The shared HTTP client owned by this actor.
    private let httpClient: HTTPClient

    /// The default token manager using client-credentials grant.
    private let defaultTokenManager: AuthzTokenManager

    /// Whether this client has been shut down.
    private var isShutdown: Bool = false

    // MARK: - Initialization

    /// Creates a new authorization client, performing UMA 2.0 discovery.
    ///
    /// Fetches the `.well-known/uma2-configuration` endpoint to obtain the
    /// server configuration (token endpoint, resource registration endpoint, etc.).
    ///
    /// - Parameter configuration: The client configuration with server URL, realm, and credentials.
    /// - Throws: `AuthzError.discoveryFailed` if the UMA discovery endpoint is unreachable
    ///   or returns an invalid response.
    public init(configuration: AuthzClientConfiguration) async throws {
        self.configuration = configuration
        self.httpClient = HTTPClient(eventLoopGroupProvider: .singleton)

        // Perform UMA discovery
        let discoveryURL = "\(configuration.authServerUrl)/realms/\(configuration.realm)/.well-known/uma2-configuration"

        var request = HTTPClientRequest(url: discoveryURL)
        request.method = .GET
        request.headers.add(name: "Accept", value: "application/json")

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            // Shut down the client since initialization failed
            try? await httpClient.shutdown()
            throw AuthzError.discoveryFailed("Failed to connect to UMA discovery endpoint: \(error.localizedDescription)")
        }

        let statusCode = Int(response.status.code)

        let responseBody: ByteBuffer
        do {
            responseBody = try await response.body.collect(upTo: 1024 * 1024)
        } catch {
            try? await httpClient.shutdown()
            throw AuthzError.discoveryFailed("Failed to read discovery response body: \(error.localizedDescription)")
        }

        guard (200...299).contains(statusCode) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes) ?? ""
            try? await httpClient.shutdown()
            throw AuthzError.discoveryFailed("UMA discovery returned HTTP \(statusCode): \(bodyString)")
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        do {
            self.serverConfiguration = try decoder.decode(ServerConfiguration.self, from: responseBody)
        } catch {
            try? await httpClient.shutdown()
            throw AuthzError.discoveryFailed("Failed to decode UMA discovery response: \(error.localizedDescription)")
        }

        // Create the default token manager (client-credentials mode)
        self.defaultTokenManager = AuthzTokenManager(
            configuration: configuration,
            serverConfiguration: serverConfiguration,
            httpClient: httpClient
        )
    }

    // MARK: - Protection API

    /// Returns a `ProtectionResource` using the default client-credentials token manager.
    ///
    /// - Returns: A `ProtectionResource` for UMA protection operations.
    public func protection() -> ProtectionResource {
        ProtectionResource(
            tokenManager: defaultTokenManager,
            httpClient: httpClient,
            configuration: configuration,
            serverConfiguration: serverConfiguration
        )
    }

    /// Returns a `ProtectionResource` using a static access token.
    ///
    /// - Parameter accessToken: A pre-obtained bearer token to use for requests.
    /// - Returns: A `ProtectionResource` authenticated with the given token.
    public func protection(accessToken: String) -> ProtectionResource {
        let tokenManager = AuthzTokenManager(staticToken: accessToken)
        return ProtectionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            configuration: configuration,
            serverConfiguration: serverConfiguration
        )
    }

    /// Returns a `ProtectionResource` using Resource Owner Password Credentials.
    ///
    /// - Parameters:
    ///   - userName: The resource owner's username.
    ///   - password: The resource owner's password.
    /// - Returns: A `ProtectionResource` authenticated via ROPC grant.
    public func protection(userName: String, password: String) -> ProtectionResource {
        let tokenManager = AuthzTokenManager(
            configuration: configuration,
            serverConfiguration: serverConfiguration,
            httpClient: httpClient,
            userName: userName,
            password: password
        )
        return ProtectionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            configuration: configuration,
            serverConfiguration: serverConfiguration
        )
    }

    // MARK: - Authorization API

    /// Returns an `AuthzAuthorizationResource` using the default client-credentials token manager.
    ///
    /// - Returns: An `AuthzAuthorizationResource` for UMA authorization operations.
    public func authorization() -> AuthzAuthorizationResource {
        AuthzAuthorizationResource(
            tokenManager: defaultTokenManager,
            httpClient: httpClient,
            tokenEndpoint: serverConfiguration.tokenEndpoint ?? "",
            clientId: configuration.clientId
        )
    }

    /// Returns an `AuthzAuthorizationResource` using a static access token.
    ///
    /// - Parameter accessToken: A pre-obtained bearer token to use for requests.
    /// - Returns: An `AuthzAuthorizationResource` authenticated with the given token.
    public func authorization(accessToken: String) -> AuthzAuthorizationResource {
        let tokenManager = AuthzTokenManager(staticToken: accessToken)
        return AuthzAuthorizationResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            tokenEndpoint: serverConfiguration.tokenEndpoint ?? "",
            clientId: configuration.clientId
        )
    }

    /// Returns an `AuthzAuthorizationResource` using Resource Owner Password Credentials.
    ///
    /// - Parameters:
    ///   - userName: The resource owner's username.
    ///   - password: The resource owner's password.
    ///   - scope: Optional OAuth scope to request.
    /// - Returns: An `AuthzAuthorizationResource` authenticated via ROPC grant.
    public func authorization(userName: String, password: String, scope: String? = nil) -> AuthzAuthorizationResource {
        let tokenManager = AuthzTokenManager(
            configuration: configuration,
            serverConfiguration: serverConfiguration,
            httpClient: httpClient,
            userName: userName,
            password: password,
            scope: scope
        )
        return AuthzAuthorizationResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            tokenEndpoint: serverConfiguration.tokenEndpoint ?? "",
            clientId: configuration.clientId
        )
    }

    // MARK: - Token Acquisition

    /// Obtains an access token using the default client-credentials grant.
    ///
    /// - Returns: An `AccessTokenResponse` containing the access token.
    /// - Throws: `AuthzError` if token acquisition fails.
    public func obtainAccessToken() async throws -> AccessTokenResponse {
        let token = try await defaultTokenManager.token()
        return AccessTokenResponse(accessToken: token)
    }

    /// Obtains an access token using Resource Owner Password Credentials.
    ///
    /// - Parameters:
    ///   - userName: The resource owner's username.
    ///   - password: The resource owner's password.
    /// - Returns: An `AccessTokenResponse` containing the access token.
    /// - Throws: `AuthzError` if token acquisition fails.
    public func obtainAccessToken(userName: String, password: String) async throws -> AccessTokenResponse {
        let tokenManager = AuthzTokenManager(
            configuration: configuration,
            serverConfiguration: serverConfiguration,
            httpClient: httpClient,
            userName: userName,
            password: password
        )
        let token = try await tokenManager.token()
        return AccessTokenResponse(accessToken: token)
    }

    // MARK: - Lifecycle

    /// Shuts down the HTTP client and releases resources.
    ///
    /// After calling this method, the client is no longer usable. Any subsequent
    /// call to `shutdown()` will throw `AuthzError.clientShutdown`.
    ///
    /// - Throws: `AuthzError.clientShutdown` if already shut down.
    public func shutdown() async throws {
        guard !isShutdown else {
            throw AuthzError.clientShutdown
        }
        isShutdown = true
        try await httpClient.shutdown()
    }
}
