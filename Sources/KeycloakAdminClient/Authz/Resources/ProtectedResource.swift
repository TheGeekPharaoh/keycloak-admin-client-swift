import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Provides CRUD operations for UMA-protected resources using the Protection API.
///
/// All methods authenticate with a bearer PAT (Protection API Token) obtained from
/// the `AuthzTokenManager`. The struct communicates with the resource registration
/// endpoint defined in the server's UMA 2.0 discovery document.
///
/// ### Usage
/// ```swift
/// let resource = ProtectedResource(
///     tokenManager: tokenManager,
///     httpClient: httpClient,
///     baseEndpoint: serverConfiguration.resourceRegistrationEndpoint!
/// )
/// let created = try await resource.create(ResourceRepresentation(name: "My Resource"))
/// ```
public struct ProtectedResource: Sendable {

    // MARK: - Properties

    private let tokenManager: AuthzTokenManager
    private let httpClient: HTTPClient
    private let baseEndpoint: String

    // MARK: - Initialization

    /// Creates a new `ProtectedResource` instance.
    ///
    /// - Parameters:
    ///   - tokenManager: The token manager used to obtain bearer PAT tokens.
    ///   - httpClient: The HTTP client for making requests.
    ///   - baseEndpoint: The resource registration endpoint URL from `ServerConfiguration`.
    public init(
        tokenManager: AuthzTokenManager,
        httpClient: HTTPClient,
        baseEndpoint: String
    ) {
        self.tokenManager = tokenManager
        self.httpClient = httpClient
        self.baseEndpoint = baseEndpoint
    }

    // MARK: - CRUD Operations

    /// Creates a new resource on the server.
    ///
    /// - Parameter resource: The resource representation to create.
    /// - Returns: The created resource with server-assigned fields (e.g., `id`).
    /// - Throws: `AuthzError` if the request fails.
    public func create(_ resource: ResourceRepresentation) async throws -> ResourceRepresentation {
        let token = try await tokenManager.token()
        let body = try JSONEncoder().encode(resource)

        var request = HTTPClientRequest(url: baseEndpoint)
        request.method = .POST
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await executeRequest(request)
        return try await decodeResponse(response)
    }

    /// Updates an existing resource on the server.
    ///
    /// - Parameter resource: The resource representation to update. Must have a non-nil `id`.
    /// - Throws: `AuthzError.invalidArgument` if the resource has no `id`.
    /// - Throws: `AuthzError` if the request fails.
    public func update(_ resource: ResourceRepresentation) async throws {
        guard let id = resource.id else {
            throw AuthzError.invalidArgument("You must provide the resource id")
        }

        let token = try await tokenManager.token()
        let body = try JSONEncoder().encode(resource)

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(encodePath(id))")
        request.method = .PUT
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await executeRequest(request)
        try await validateResponse(response)
    }

    /// Finds a resource by its identifier.
    ///
    /// - Parameter id: The resource identifier.
    /// - Returns: The resource representation.
    /// - Throws: `AuthzError` if the resource is not found or the request fails.
    public func findById(_ id: String) async throws -> ResourceRepresentation {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(encodePath(id))")
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try await decodeResponse(response)
    }

    /// Finds a resource by name where the owner is the resource server itself.
    ///
    /// - Parameter name: The resource name to search for.
    /// - Returns: The matching resource, or `nil` if not found.
    /// - Throws: `AuthzError` if the request fails.
    public func findByName(_ name: String) async throws -> ResourceRepresentation? {
        let results: [ResourceRepresentation] = try await findDeep(
            name: name,
            exactName: true
        )
        return results.first
    }

    /// Finds a resource by name and owner identifier.
    ///
    /// - Parameters:
    ///   - name: The resource name to search for.
    ///   - ownerId: The owner identifier.
    /// - Returns: The matching resource, or `nil` if not found.
    /// - Throws: `AuthzError` if the request fails.
    public func findByName(_ name: String, ownerId: String) async throws -> ResourceRepresentation? {
        let results: [ResourceRepresentation] = try await findDeep(
            name: name,
            owner: ownerId,
            exactName: true
        )
        return results.first
    }

    /// Finds resources by URI.
    ///
    /// - Parameter uri: The resource URI to search for.
    /// - Returns: A list of matching resource representations.
    /// - Throws: `AuthzError` if the request fails.
    public func findByUri(_ uri: String) async throws -> [ResourceRepresentation] {
        try await findDeep(uri: uri)
    }

    /// Finds resources that best match the given URI.
    ///
    /// - Parameter uri: The URI to match against.
    /// - Returns: A list of matching resource representations.
    /// - Throws: `AuthzError` if the request fails.
    public func findByMatchingUri(_ uri: String) async throws -> [ResourceRepresentation] {
        try await findDeep(uri: uri, matchingUri: true)
    }

    /// Queries the server for resource IDs matching the given criteria.
    ///
    /// - Parameters:
    ///   - id: Optional resource ID filter.
    ///   - name: Optional resource name filter.
    ///   - uri: Optional resource URI filter.
    ///   - owner: Optional owner filter.
    ///   - type: Optional resource type filter.
    ///   - scope: Optional scope filter.
    ///   - matchingUri: Whether to use URI matching mode.
    ///   - firstResult: The index of the first result to return.
    ///   - maxResult: The maximum number of results to return.
    /// - Returns: An array of resource ID strings.
    /// - Throws: `AuthzError` if the request fails.
    public func findIds(
        id: String? = nil,
        name: String? = nil,
        uri: String? = nil,
        owner: String? = nil,
        type: String? = nil,
        scope: String? = nil,
        matchingUri: Bool = false,
        firstResult: Int? = nil,
        maxResult: Int? = nil
    ) async throws -> [String] {
        let token = try await tokenManager.token()
        let url = buildQueryURL(
            id: id, name: name, uri: uri, owner: owner,
            type: type, scope: scope, matchingUri: matchingUri,
            exactName: false, deep: false,
            firstResult: firstResult, maxResult: maxResult
        )

        var request = HTTPClientRequest(url: url)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try await decodeResponse(response)
    }

    /// Queries the server for full resource representations matching the given criteria.
    ///
    /// - Parameters:
    ///   - id: Optional resource ID filter.
    ///   - name: Optional resource name filter.
    ///   - uri: Optional resource URI filter.
    ///   - owner: Optional owner filter.
    ///   - type: Optional resource type filter.
    ///   - scope: Optional scope filter.
    ///   - matchingUri: Whether to use URI matching mode.
    ///   - exactName: Whether name matching should be exact.
    ///   - firstResult: The index of the first result to return.
    ///   - maxResult: The maximum number of results to return.
    /// - Returns: An array of resource representations.
    /// - Throws: `AuthzError` if the request fails.
    public func find(
        id: String? = nil,
        name: String? = nil,
        uri: String? = nil,
        owner: String? = nil,
        type: String? = nil,
        scope: String? = nil,
        matchingUri: Bool = false,
        exactName: Bool = false,
        firstResult: Int? = nil,
        maxResult: Int? = nil
    ) async throws -> [ResourceRepresentation] {
        try await findDeep(
            id: id, name: name, uri: uri, owner: owner,
            type: type, scope: scope, matchingUri: matchingUri,
            exactName: exactName,
            firstResult: firstResult, maxResult: maxResult
        )
    }

    /// Returns all resource IDs registered on the server.
    ///
    /// - Returns: An array of resource ID strings.
    /// - Throws: `AuthzError` if the request fails.
    public func findAll() async throws -> [String] {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: baseEndpoint)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try await decodeResponse(response)
    }

    /// Deletes a resource by its identifier.
    ///
    /// - Parameter id: The resource identifier to delete.
    /// - Throws: `AuthzError` if the request fails.
    public func delete(_ id: String) async throws {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(encodePath(id))")
        request.method = .DELETE
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        try await validateResponse(response)
    }

    // MARK: - Private Helpers

    /// Internal find method with deep=true for returning full representations.
    private func findDeep(
        id: String? = nil,
        name: String? = nil,
        uri: String? = nil,
        owner: String? = nil,
        type: String? = nil,
        scope: String? = nil,
        matchingUri: Bool = false,
        exactName: Bool = false,
        firstResult: Int? = nil,
        maxResult: Int? = nil
    ) async throws -> [ResourceRepresentation] {
        let token = try await tokenManager.token()
        let url = buildQueryURL(
            id: id, name: name, uri: uri, owner: owner,
            type: type, scope: scope, matchingUri: matchingUri,
            exactName: exactName, deep: true,
            firstResult: firstResult, maxResult: maxResult
        )

        var request = HTTPClientRequest(url: url)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try await decodeResponse(response)
    }

    /// Builds a URL with query parameters for find operations.
    private func buildQueryURL(
        id: String?,
        name: String?,
        uri: String?,
        owner: String?,
        type: String?,
        scope: String?,
        matchingUri: Bool,
        exactName: Bool,
        deep: Bool,
        firstResult: Int?,
        maxResult: Int?
    ) -> String {
        var components = URLComponents(string: baseEndpoint)!
        var queryItems: [URLQueryItem] = []

        if let id { queryItems.append(URLQueryItem(name: "_id", value: id)) }
        if let name { queryItems.append(URLQueryItem(name: "name", value: name)) }
        if let uri { queryItems.append(URLQueryItem(name: "uri", value: uri)) }
        if let owner { queryItems.append(URLQueryItem(name: "owner", value: owner)) }
        if let type { queryItems.append(URLQueryItem(name: "type", value: type)) }
        if let scope { queryItems.append(URLQueryItem(name: "scope", value: scope)) }

        if matchingUri {
            queryItems.append(URLQueryItem(name: "matchingUri", value: "true"))
        }
        if exactName {
            queryItems.append(URLQueryItem(name: "exactName", value: "true"))
        }
        if deep {
            queryItems.append(URLQueryItem(name: "deep", value: "true"))
        }
        if let firstResult {
            queryItems.append(URLQueryItem(name: "first", value: String(firstResult)))
        }
        if let maxResult {
            queryItems.append(URLQueryItem(name: "max", value: String(maxResult)))
        } else {
            queryItems.append(URLQueryItem(name: "max", value: "-1"))
        }

        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }

        return components.url!.absoluteString
    }

    /// Executes an HTTP request and returns the response.
    private func executeRequest(_ request: HTTPClientRequest) async throws -> HTTPClientResponse {
        do {
            return try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw AuthzError.httpError(status: 0, body: "Network error: \(error.localizedDescription)")
        }
    }

    /// Validates that the response has a success status code.
    private func validateResponse(_ response: HTTPClientResponse) async throws {
        let status = Int(response.status.code)
        guard (200...299).contains(status) else {
            let body = try? await response.body.collect(upTo: 1024 * 1024)
            let bodyString = body.flatMap { $0.getString(at: $0.readerIndex, length: $0.readableBytes) }
            throw AuthzError.httpError(status: status, body: bodyString)
        }
    }

    /// Decodes a JSON response body into the specified type.
    private func decodeResponse<T: Decodable>(_ response: HTTPClientResponse) async throws -> T {
        let status = Int(response.status.code)
        let body: ByteBuffer
        do {
            body = try await response.body.collect(upTo: 1024 * 1024)
        } catch {
            throw AuthzError.invalidResponse("Failed to read response body: \(error.localizedDescription)")
        }

        guard (200...299).contains(status) else {
            let bodyString = body.getString(at: body.readerIndex, length: body.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: body)
        } catch {
            throw AuthzError.invalidResponse("Failed to decode response: \(error.localizedDescription)")
        }
    }

    /// Percent-encodes a path segment for safe use in URLs.
    private func encodePath(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }
}
