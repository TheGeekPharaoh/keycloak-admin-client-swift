import AsyncHTTPClient
import NIOCore
import NIOHTTP1
import Foundation

/// Core client configuration types for the Keycloak Admin Client.
///
/// This file contains:
/// - ``GrantType`` — the OAuth 2.0 grant type used to acquire access tokens
/// - ``KeycloakConfiguration`` — the immutable configuration value type passed to ``KeycloakClient``
/// - ``KeycloakClient`` — the central actor for all Keycloak Admin API interactions

// MARK: - GrantType

/// The OAuth 2.0 grant type used when acquiring an access token from Keycloak.
///
/// Keycloak supports multiple grant types; this library covers the two most
/// common server-side flows:
///
/// - ``password``: The resource owner supplies credentials directly. Requires
///   both `username` and `password` in the configuration.
/// - ``clientCredentials``: The client authenticates with its own credentials
///   (no end-user involved). Suitable for machine-to-machine flows.
///
/// Pass the appropriate case to ``KeycloakConfiguration/init(serverURL:realm:clientId:clientSecret:grantType:username:password:scope:)``.
public enum GrantType: String, Sendable {

    /// OAuth 2.0 Resource Owner Password Credentials grant (`"password"`).
    ///
    /// The token endpoint receives the end-user's `username` and `password`
    /// directly. Use this for admin tooling or trusted first-party apps where
    /// delegated flows are not feasible.
    case password = "password"

    /// OAuth 2.0 Client Credentials grant (`"client_credentials"`).
    ///
    /// The client authenticates with its own `clientId` and `clientSecret`.
    /// No end-user credentials are involved, making this the preferred choice
    /// for service-to-service and daemon workloads.
    case clientCredentials = "client_credentials"
}

// MARK: - KeycloakConfiguration

/// Immutable configuration used to initialise a ``KeycloakClient``.
///
/// `KeycloakConfiguration` captures every parameter required to connect to a
/// Keycloak server and acquire access tokens. It is validated eagerly in
/// ``init(serverURL:realm:clientId:clientSecret:grantType:username:password:scope:)``:
/// invalid combinations (e.g. requesting the ``GrantType/password`` grant
/// without supplying credentials) throw ``KeycloakError/invalidConfiguration(_:)``
/// before any network I/O occurs.
///
/// ### Example — password grant
/// ```swift
/// let config = try KeycloakConfiguration(
///     serverURL: "https://keycloak.example.com",
///     realm: "master",
///     clientId: "admin-cli",
///     grantType: .password,
///     username: "admin",
///     password: "secret"
/// )
/// ```
///
/// ### Example — client-credentials grant
/// ```swift
/// let config = try KeycloakConfiguration(
///     serverURL: "https://keycloak.example.com",
///     realm: "my-realm",
///     clientId: "my-service",
///     clientSecret: "client-secret-value",
///     grantType: .clientCredentials
/// )
/// ```
public struct KeycloakConfiguration: Sendable {

    // MARK: Properties

    /// The base URL of the Keycloak server, without a trailing slash.
    ///
    /// Example: `"https://keycloak.example.com"`
    public let serverURL: String

    /// The Keycloak realm against which all API calls are made.
    ///
    /// Example: `"master"`, `"my-app-realm"`
    public let realm: String

    /// The `client_id` registered in the target realm.
    public let clientId: String

    /// The `client_secret` associated with the client, or `nil` for public clients.
    ///
    /// When `nil`, ``isPublicClient`` returns `true`.
    public let clientSecret: String?

    /// The OAuth 2.0 grant type used to obtain access tokens.
    ///
    /// Determines which credential fields are required at initialisation time.
    public let grantType: GrantType

    /// The end-user's username, required when ``grantType`` is ``GrantType/password``.
    public let username: String?

    /// The end-user's password, required when ``grantType`` is ``GrantType/password``.
    public let password: String?

    /// An optional OAuth 2.0 scope string sent with every token request.
    ///
    /// Example: `"openid profile email"`
    public let scope: String?

    // MARK: Computed Properties

    /// The full URL of the OpenID Connect token endpoint for the configured realm.
    ///
    /// Constructed as `{serverURL}/realms/{realm}/protocol/openid-connect/token`.
    public var tokenURL: String {
        "\(serverURL)/realms/\(realm)/protocol/openid-connect/token"
    }

    /// The full URL of the OpenID Connect logout endpoint for the configured realm.
    ///
    /// Constructed as `{serverURL}/realms/{realm}/protocol/openid-connect/logout`.
    public var logoutURL: String {
        "\(serverURL)/realms/\(realm)/protocol/openid-connect/logout"
    }

    /// `true` when no ``clientSecret`` was supplied; `false` for confidential clients.
    ///
    /// Public clients cannot use ``GrantType/clientCredentials`` reliably because
    /// they cannot keep a secret, but this property is informational only —
    /// ``init(serverURL:realm:clientId:clientSecret:grantType:username:password:scope:)``
    /// does not enforce that combination.
    public var isPublicClient: Bool {
        clientSecret == nil
    }

    // MARK: Initialiser

    /// Creates and validates a `KeycloakConfiguration`.
    ///
    /// Validation rules applied at construction time:
    /// - When `grantType == .password`, both `username` **and** `password` must be
    ///   non-`nil`. If either is missing,
    ///   ``KeycloakError/invalidConfiguration(_:)`` is thrown.
    /// - When `grantType == .clientCredentials`, `username` and `password` are
    ///   not required and are silently ignored even if provided.
    ///
    /// No network I/O is performed during initialisation.
    ///
    /// - Parameters:
    ///   - serverURL: Base URL of the Keycloak server (no trailing slash).
    ///   - realm: Target realm name.
    ///   - clientId: The registered `client_id`.
    ///   - clientSecret: The `client_secret`, or `nil` for public clients.
    ///   - grantType: OAuth 2.0 grant type. Defaults to ``GrantType/clientCredentials``.
    ///   - username: End-user username. Required for ``GrantType/password``.
    ///   - password: End-user password. Required for ``GrantType/password``.
    ///   - scope: Optional OAuth 2.0 scope string.
    /// - Throws: ``KeycloakError/invalidConfiguration(_:)`` when required
    ///   credential fields are absent for the chosen grant type.
    public init(
        serverURL: String,
        realm: String,
        clientId: String,
        clientSecret: String? = nil,
        grantType: GrantType = .clientCredentials,
        username: String? = nil,
        password: String? = nil,
        scope: String? = nil
    ) throws {
        if grantType == .password {
            guard username != nil else {
                throw KeycloakError.invalidConfiguration(
                    "username is required when using the password grant type"
                )
            }
            guard password != nil else {
                throw KeycloakError.invalidConfiguration(
                    "password is required when using the password grant type"
                )
            }
        }

        self.serverURL = serverURL
        self.realm = realm
        self.clientId = clientId
        self.clientSecret = clientSecret
        self.grantType = grantType
        self.username = username
        self.password = password
        self.scope = scope
    }
}

// MARK: - KeycloakClient

/// Central actor for interacting with the Keycloak Admin REST API.
///
/// Create one instance per Keycloak connection and share it across your
/// application. The actor guarantees safe concurrent access to internal state
/// (token cache, HTTP client) under Swift 6 strict concurrency.
///
/// ### Example — basic usage
/// ```swift
/// let config = try KeycloakConfiguration(
///     serverURL: "https://keycloak.example.com",
///     realm: "master",
///     clientId: "admin-cli",
///     grantType: .password,
///     username: "admin",
///     password: "secret"
/// )
/// let client = KeycloakClient(configuration: config)
/// // ... perform operations ...
/// try await client.shutdown()
/// ```
///
/// ### Lifecycle
/// Always call ``shutdown()`` when the client is no longer needed. If you
/// supplied an external `HTTPClient`, you remain responsible for shutting it
/// down separately.
public actor KeycloakClient {
    /// The immutable configuration used to connect to Keycloak.
    public let configuration: KeycloakConfiguration

    // Internal state
    let tokenManager: TokenManager
    private let httpClient: HTTPClient
    private let ownsHTTPClient: Bool
    private var isShutdown: Bool = false

    // MARK: Initialization

    /// Initialize with an externally-owned `HTTPClient`.
    ///
    /// The caller is responsible for shutting down the `HTTPClient` when done.
    /// Calling ``shutdown()`` on this client will **not** shut down the
    /// external `HTTPClient`.
    ///
    /// - Parameters:
    ///   - configuration: The Keycloak connection configuration.
    ///   - httpClient: An externally managed `AsyncHTTPClient.HTTPClient`.
    public init(configuration: KeycloakConfiguration, httpClient: HTTPClient) {
        self.configuration = configuration
        self.httpClient = httpClient
        self.ownsHTTPClient = false
        self.tokenManager = TokenManager(configuration: configuration, httpClient: httpClient)
    }

    /// Initialize with an internally-created `HTTPClient`.
    ///
    /// The client creates and owns its own `HTTPClient` using the singleton
    /// event loop group. Calling ``shutdown()`` will shut down this internal
    /// `HTTPClient`.
    ///
    /// - Parameter configuration: The Keycloak connection configuration.
    public init(configuration: KeycloakConfiguration) {
        self.configuration = configuration
        self.httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        self.ownsHTTPClient = true
        self.tokenManager = TokenManager(configuration: configuration, httpClient: self.httpClient)
    }

    // MARK: Lifecycle

    /// Logs out the current session and shuts down the internal HTTP client
    /// (if internally owned).
    ///
    /// After calling this method, any subsequent operation on the client will
    /// throw ``KeycloakError/clientShutdown``. This method is idempotent —
    /// calling it multiple times has no additional effect.
    public func shutdown() async throws {
        guard !isShutdown else { return }
        isShutdown = true
        try? await tokenManager.logout()
        if ownsHTTPClient {
            try await httpClient.shutdown()
        }
    }

    // MARK: - Internal helpers

    /// Throws ``KeycloakError/clientShutdown`` if the client has been shut down.
    ///
    /// Called by all execution methods (added in task 5.2) before performing
    /// any network I/O.
    func ensureNotShutdown() throws {
        if isShutdown {
            throw KeycloakError.clientShutdown
        }
    }

    /// Returns the underlying `HTTPClient` for use by resource structs and
    /// execution methods.
    func getHTTPClient() -> HTTPClient {
        httpClient
    }

    // MARK: - JSON Decoding

    /// Shared JSON decoder for all API response decoding.
    ///
    /// Uses a plain decoder (no `.convertFromSnakeCase`) because all DTO types
    /// declare explicit `CodingKeys` to handle non-standard JSON field names.
    private let decoder = JSONDecoder()

    // MARK: - URL Construction

    /// Percent-encodes a single path segment so it is safe to embed in a URL path.
    ///
    /// Characters that are not valid in a URL path component (spaces, `/`, `?`,
    /// `#`, non-ASCII, etc.) are percent-encoded. This method uses a custom
    /// `CharacterSet` that removes `/` and `?` from `.urlPathAllowed` to ensure
    /// those characters are encoded when they appear *within* a segment.
    ///
    /// - Parameter segment: The raw, unencoded path segment string.
    /// - Returns: The percent-encoded segment safe for URL path use.
    func encodePathSegment(_ segment: String) -> String {
        // urlPathAllowed includes '/' and '?' which are valid path characters
        // but must be encoded when they appear *inside* a single segment.
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "/?#")
        return segment.addingPercentEncoding(withAllowedCharacters: allowed) ?? segment
    }

    /// Builds a full URL string by appending non-nil query parameters.
    ///
    /// - Parameters:
    ///   - path: The base URL path (e.g. `https://keycloak.example.com/admin/realms`).
    ///   - queryParams: Key-value pairs to append. Pairs where the value is `nil` are omitted.
    /// - Returns: The complete URL string with query parameters appended.
    private func buildURLWithQuery(path: String, queryParams: [(String, String?)]) -> String {
        let validParams = queryParams.compactMap { (key, value) -> String? in
            guard let v = value else { return nil }
            let encodedKey = key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key
            let encodedValue = v.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? v
            return "\(encodedKey)=\(encodedValue)"
        }
        if validParams.isEmpty { return path }
        return "\(path)?\(validParams.joined(separator: "&"))"
    }

    // MARK: - Request Building

    /// Constructs an `HTTPClientRequest` from the given parameters.
    ///
    /// Sets the HTTP method, appends query parameters to the URL, and encodes
    /// the body as JSON when non-nil. Does **not** add the `Authorization` header —
    /// that is handled by the `execute` family of methods.
    ///
    /// - Parameters:
    ///   - method: The HTTP method (GET, POST, PUT, DELETE, etc.).
    ///   - path: The full URL path for the request.
    ///   - body: An optional `Encodable` value to serialize as JSON in the request body.
    ///   - queryParams: Key-value pairs to append as query parameters. Nil values are filtered out.
    /// - Returns: A configured `HTTPClientRequest` ready for token injection and execution.
    func buildRequest(
        method: HTTPMethod,
        path: String,
        body: (some Encodable)? = Optional<String>.none,
        queryParams: [(String, String?)] = []
    ) throws -> HTTPClientRequest {
        let url = buildURLWithQuery(path: path, queryParams: queryParams)
        var request = HTTPClientRequest(url: url)
        request.method = method

        if let body = body {
            let data = try JSONEncoder().encode(body)
            request.headers.add(name: "Content-Type", value: "application/json")
            request.body = .bytes(ByteBuffer(data: data))
        }

        return request
    }

    // MARK: - HTTP Execution

    /// Executes an HTTP request and decodes the response body as the given type.
    ///
    /// This method handles the full lifecycle:
    /// 1. Checks the client has not been shut down.
    /// 2. Acquires a valid access token from the `TokenManager`.
    /// 3. Builds the request with Bearer token injection.
    /// 4. Sends the request via `HTTPClient`.
    /// 5. Decodes a 2xx response body as `T`.
    /// 6. On 401: invalidates the token and throws ``KeycloakError/unauthorized``.
    /// 7. On other non-2xx: attempts to decode a ``KeycloakErrorPayload`` and throws ``KeycloakError/httpError(status:payload:)``.
    ///
    /// - Parameters:
    ///   - method: The HTTP method.
    ///   - path: The full URL path.
    ///   - body: An optional `Encodable` request body.
    ///   - queryParams: Query parameters (nil values are filtered).
    ///   - type: The `Decodable` type to decode the response into.
    /// - Returns: The decoded response of type `T`.
    /// - Throws: ``KeycloakError`` on auth, HTTP, decoding, or network failures.
    public func execute<T: Decodable & Sendable>(
        _ method: HTTPMethod,
        path: String,
        body: (some Encodable)? = Optional<String>.none,
        queryParams: [(String, String?)] = [],
        as type: T.Type
    ) async throws -> T {
        try ensureNotShutdown()

        let token = try await tokenManager.validAccessToken()

        var request: HTTPClientRequest
        do {
            request = try buildRequest(method: method, path: path, body: body, queryParams: queryParams)
        } catch {
            throw KeycloakError.decodingError(underlying: error)
        }
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw KeycloakError.networkError(underlying: error)
        }

        let status = Int(response.status.code)

        if (200...299).contains(status) {
            let responseBody: ByteBuffer
            do {
                responseBody = try await response.body.collect(upTo: 10_485_760)
            } catch {
                throw KeycloakError.networkError(underlying: error)
            }
            do {
                return try decoder.decode(T.self, from: responseBody)
            } catch {
                throw KeycloakError.decodingError(underlying: error)
            }
        } else if status == 401 {
            await tokenManager.invalidate()
            throw KeycloakError.unauthorized
        } else {
            let responseBody = try? await response.body.collect(upTo: 10_485_760)
            let payload: KeycloakErrorPayload?
            if let responseBody {
                payload = try? decoder.decode(KeycloakErrorPayload.self, from: responseBody)
            } else {
                payload = nil
            }
            throw KeycloakError.httpError(status: status, payload: payload)
        }
    }

    /// Executes an HTTP request expecting a 2xx response with no meaningful body.
    ///
    /// Follows the same auth and error handling as ``execute(_:path:body:queryParams:as:)``
    /// but discards the response body on success.
    ///
    /// - Parameters:
    ///   - method: The HTTP method.
    ///   - path: The full URL path.
    ///   - body: An optional `Encodable` request body.
    ///   - queryParams: Query parameters (nil values are filtered).
    /// - Throws: ``KeycloakError`` on auth, HTTP, or network failures.
    public func executeVoid(
        _ method: HTTPMethod,
        path: String,
        body: (some Encodable)? = Optional<String>.none,
        queryParams: [(String, String?)] = []
    ) async throws {
        try ensureNotShutdown()

        let token = try await tokenManager.validAccessToken()

        var request: HTTPClientRequest
        do {
            request = try buildRequest(method: method, path: path, body: body, queryParams: queryParams)
        } catch {
            throw KeycloakError.decodingError(underlying: error)
        }
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw KeycloakError.networkError(underlying: error)
        }

        let status = Int(response.status.code)

        if (200...299).contains(status) {
            // Success — discard response body
            return
        } else if status == 401 {
            await tokenManager.invalidate()
            throw KeycloakError.unauthorized
        } else {
            let responseBody = try? await response.body.collect(upTo: 10_485_760)
            let payload: KeycloakErrorPayload?
            if let responseBody {
                payload = try? decoder.decode(KeycloakErrorPayload.self, from: responseBody)
            } else {
                payload = nil
            }
            throw KeycloakError.httpError(status: status, payload: payload)
        }
    }

    /// Executes an HTTP request expecting a 201 Created response with a `Location` header.
    ///
    /// Used after POST-create calls where Keycloak returns the new resource's URL
    /// in the `Location` header. Extracts and returns the last path component
    /// (the resource ID).
    ///
    /// - Parameters:
    ///   - method: The HTTP method (typically `.POST`).
    ///   - path: The full URL path.
    ///   - body: An optional `Encodable` request body.
    ///   - queryParams: Query parameters (nil values are filtered).
    /// - Returns: The last path component from the `Location` header (the created resource ID).
    /// - Throws: ``KeycloakError`` on auth, HTTP, or network failures, or if the
    ///   `Location` header is missing on a 201 response.
    public func executeCreated(
        _ method: HTTPMethod,
        path: String,
        body: (some Encodable)? = Optional<String>.none,
        queryParams: [(String, String?)] = []
    ) async throws -> String {
        try ensureNotShutdown()

        let token = try await tokenManager.validAccessToken()

        var request: HTTPClientRequest
        do {
            request = try buildRequest(method: method, path: path, body: body, queryParams: queryParams)
        } catch {
            throw KeycloakError.decodingError(underlying: error)
        }
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw KeycloakError.networkError(underlying: error)
        }

        let status = Int(response.status.code)

        if status == 201 {
            guard let location = response.headers.first(name: "Location") else {
                throw KeycloakError.httpError(status: 201, payload: nil)
            }
            // Extract the last path component as the resource ID
            let components = location.split(separator: "/")
            guard let lastComponent = components.last else {
                throw KeycloakError.httpError(status: 201, payload: nil)
            }
            return String(lastComponent)
        } else if (200...299).contains(status) {
            // 2xx but not 201 — unexpected for a create call
            throw KeycloakError.httpError(status: status, payload: nil)
        } else if status == 401 {
            await tokenManager.invalidate()
            throw KeycloakError.unauthorized
        } else {
            let responseBody = try? await response.body.collect(upTo: 10_485_760)
            let payload: KeycloakErrorPayload?
            if let responseBody {
                payload = try? decoder.decode(KeycloakErrorPayload.self, from: responseBody)
            } else {
                payload = nil
            }
            throw KeycloakError.httpError(status: status, payload: payload)
        }
    }

    // MARK: - Resource Entry Points

    /// Returns the top-level realms resource.
    public func realms() -> RealmsResource {
        RealmsResource(client: self, basePath: "\(configuration.serverURL)/admin/realms")
    }

    /// Convenience accessor for a specific realm resource.
    public func realm(_ realmName: String) -> RealmResource {
        RealmResource(client: self, basePath: "\(configuration.serverURL)/admin/realms/\(realmName)")
    }

    /// Returns the server info resource.
    public func serverInfo() -> ServerInfoResource {
        ServerInfoResource(client: self, basePath: "\(configuration.serverURL)/admin/serverinfo")
    }
}
