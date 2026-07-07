import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// UMA Permission Ticket management — create tickets for UMA flows and manage
/// `PermissionTicketRepresentation` objects.
///
/// All methods attach a bearer token obtained from the `AuthzTokenManager` to
/// outgoing requests. The struct is lightweight and stack-allocated, holding
/// immutable references to the shared token manager and HTTP client.
public struct PermissionResource: Sendable {

    private let tokenManager: AuthzTokenManager
    private let httpClient: HTTPClient
    private let baseEndpoint: String

    /// Creates a new `PermissionResource` instance.
    ///
    /// - Parameters:
    ///   - tokenManager: The token manager providing bearer tokens for requests.
    ///   - httpClient: The shared HTTP client for making requests.
    ///   - baseEndpoint: The UMA permission endpoint URL (from `ServerConfiguration.permissionEndpoint`).
    public init(tokenManager: AuthzTokenManager, httpClient: HTTPClient, baseEndpoint: String) {
        self.tokenManager = tokenManager
        self.httpClient = httpClient
        self.baseEndpoint = baseEndpoint
    }

    // MARK: - Create

    /// Creates a permission ticket from a single permission request.
    ///
    /// Wraps the request in a JSON array and POSTs to the permission endpoint.
    ///
    /// - Parameter request: The permission request to submit.
    /// - Returns: The permission response containing the ticket.
    /// - Throws: `AuthzError` on network, decoding, or authorization errors.
    public func create(_ request: PermissionRequest) async throws -> PermissionResponse {
        return try await create([request])
    }

    /// Creates a permission ticket from multiple permission requests.
    ///
    /// Validates that the array is non-empty, then POSTs the JSON array to the
    /// permission endpoint.
    ///
    /// - Parameter requests: The array of permission requests to submit.
    /// - Returns: The permission response containing the ticket.
    /// - Throws: `AuthzError.invalidArgument` if the array is empty.
    ///           `AuthzError` on network, decoding, or authorization errors.
    public func create(_ requests: [PermissionRequest]) async throws -> PermissionResponse {
        guard !requests.isEmpty else {
            throw AuthzError.invalidArgument("Permission requests array must not be empty")
        }

        let token = try await tokenManager.token()
        let body = try JSONEncoder().encode(requests)

        var request = HTTPClientRequest(url: baseEndpoint)
        request.method = .POST
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)
        let responseBody = try await response.body.collect(upTo: 1024 * 1024)

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        return try JSONDecoder().decode(PermissionResponse.self, from: responseBody)
    }

    /// Creates a permission ticket representation on the server.
    ///
    /// POSTs the ticket to `baseEndpoint/ticket`.
    ///
    /// - Parameter ticket: The permission ticket representation to create.
    /// - Returns: The created permission ticket representation.
    /// - Throws: `AuthzError` on network, decoding, or authorization errors.
    public func create(_ ticket: PermissionTicketRepresentation) async throws -> PermissionTicketRepresentation {
        let token = try await tokenManager.token()
        let body = try JSONEncoder().encode(ticket)

        var request = HTTPClientRequest(url: "\(baseEndpoint)/ticket")
        request.method = .POST
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)
        let responseBody = try await response.body.collect(upTo: 1024 * 1024)

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        return try JSONDecoder().decode(PermissionTicketRepresentation.self, from: responseBody)
    }

    // MARK: - Find

    /// Finds permission tickets matching the given criteria.
    ///
    /// - Parameters:
    ///   - resourceId: Filter by resource ID.
    ///   - scopeId: Filter by scope ID.
    ///   - owner: Filter by owner.
    ///   - requester: Filter by requester.
    ///   - granted: Filter by granted status.
    ///   - returnNames: Whether to return human-readable names.
    ///   - firstResult: Pagination offset.
    ///   - maxResult: Maximum number of results.
    /// - Returns: An array of matching permission ticket representations.
    /// - Throws: `AuthzError` on network, decoding, or authorization errors.
    public func find(
        resourceId: String? = nil,
        scopeId: String? = nil,
        owner: String? = nil,
        requester: String? = nil,
        granted: Bool? = nil,
        returnNames: Bool? = nil,
        firstResult: Int? = nil,
        maxResult: Int? = nil
    ) async throws -> [PermissionTicketRepresentation] {
        let token = try await tokenManager.token()
        let url = buildURL(base: baseEndpoint, queryParams: buildFindQueryParams(
            resourceId: resourceId,
            scopeId: scopeId,
            owner: owner,
            requester: requester,
            granted: granted,
            returnNames: returnNames,
            firstResult: firstResult,
            maxResult: maxResult
        ))

        var request = HTTPClientRequest(url: url)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)
        let responseBody = try await response.body.collect(upTo: 1024 * 1024)

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        return try JSONDecoder().decode([PermissionTicketRepresentation].self, from: responseBody)
    }

    /// Finds permission tickets by scope ID.
    ///
    /// - Parameter scopeId: The scope ID to filter by.
    /// - Returns: An array of matching permission ticket representations.
    /// - Throws: `AuthzError` on network, decoding, or authorization errors.
    public func findByScope(_ scopeId: String) async throws -> [PermissionTicketRepresentation] {
        return try await find(scopeId: scopeId)
    }

    /// Finds permission tickets by resource ID.
    ///
    /// - Parameter resourceId: The resource ID to filter by.
    /// - Returns: An array of matching permission ticket representations.
    /// - Throws: `AuthzError` on network, decoding, or authorization errors.
    public func findByResource(_ resourceId: String) async throws -> [PermissionTicketRepresentation] {
        return try await find(resourceId: resourceId)
    }

    // MARK: - Count

    /// Returns the count of permission tickets matching the given criteria.
    ///
    /// Sends a GET request to `baseEndpoint/count` and parses the plain-text
    /// integer response.
    ///
    /// - Parameters:
    ///   - resourceId: Filter by resource ID.
    ///   - scopeId: Filter by scope ID.
    ///   - owner: Filter by owner.
    ///   - requester: Filter by requester.
    ///   - granted: Filter by granted status.
    /// - Returns: The count of matching permission tickets.
    /// - Throws: `AuthzError` on network or parse errors.
    public func count(
        resourceId: String? = nil,
        scopeId: String? = nil,
        owner: String? = nil,
        requester: String? = nil,
        granted: Bool? = nil
    ) async throws -> Int {
        let token = try await tokenManager.token()

        var queryParams: [(String, String)] = []
        if let resourceId { queryParams.append(("resourceId", resourceId)) }
        if let scopeId { queryParams.append(("scopeId", scopeId)) }
        if let owner { queryParams.append(("owner", owner)) }
        if let requester { queryParams.append(("requester", requester)) }
        if let granted { queryParams.append(("granted", String(granted))) }

        let url = buildURL(base: "\(baseEndpoint)/count", queryParams: queryParams)

        var request = HTTPClientRequest(url: url)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)
        let responseBody = try await response.body.collect(upTo: 1024 * 1024)

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        guard let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes),
              let count = Int(bodyString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            throw AuthzError.invalidResponse("Failed to parse count response as integer")
        }

        return count
    }

    // MARK: - Update

    /// Updates an existing permission ticket on the server.
    ///
    /// Sends a PUT request with the ticket JSON to the base endpoint.
    ///
    /// - Parameter ticket: The permission ticket representation to update.
    /// - Throws: `AuthzError` on network or authorization errors.
    public func update(_ ticket: PermissionTicketRepresentation) async throws {
        let token = try await tokenManager.token()
        let body = try JSONEncoder().encode(ticket)

        var request = HTTPClientRequest(url: baseEndpoint)
        request.method = .PUT
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)

        guard (200...299).contains(status) else {
            let responseBody = try await response.body.collect(upTo: 1024 * 1024)
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }
    }

    // MARK: - Delete

    /// Deletes a permission ticket by its ID.
    ///
    /// Sends a DELETE request to `baseEndpoint/ticketId`.
    ///
    /// - Parameter ticketId: The ID of the ticket to delete.
    /// - Throws: `AuthzError` on network or authorization errors.
    public func delete(_ ticketId: String) async throws {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(ticketId)")
        request.method = .DELETE
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await httpClient.execute(request, timeout: .seconds(30))
        let status = Int(response.status.code)

        guard (200...299).contains(status) else {
            let responseBody = try await response.body.collect(upTo: 1024 * 1024)
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }
    }

    // MARK: - Private Helpers

    /// Builds query parameters for the `find` method.
    private func buildFindQueryParams(
        resourceId: String?,
        scopeId: String?,
        owner: String?,
        requester: String?,
        granted: Bool?,
        returnNames: Bool?,
        firstResult: Int?,
        maxResult: Int?
    ) -> [(String, String)] {
        var params: [(String, String)] = []
        if let resourceId { params.append(("resourceId", resourceId)) }
        if let scopeId { params.append(("scopeId", scopeId)) }
        if let owner { params.append(("owner", owner)) }
        if let requester { params.append(("requester", requester)) }
        if let granted { params.append(("granted", String(granted))) }
        if let returnNames { params.append(("returnNames", String(returnNames))) }
        if let firstResult { params.append(("first", String(firstResult))) }
        if let maxResult { params.append(("max", String(maxResult))) }
        return params
    }

    /// Builds a URL string with query parameters appended.
    private func buildURL(base: String, queryParams: [(String, String)]) -> String {
        guard !queryParams.isEmpty else { return base }
        let query = queryParams
            .map { "\($0.0)=\(percentEncode($0.1))" }
            .joined(separator: "&")
        return "\(base)?\(query)"
    }

    /// Percent-encodes a value for safe inclusion in a URL query string.
    private func percentEncode(_ value: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}
