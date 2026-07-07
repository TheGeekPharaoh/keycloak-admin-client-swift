import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Manages UMA user-managed permission policies scoped to a specific resource.
///
/// `AuthzPolicyResource` provides CRUD operations for `UmaPermissionRepresentation`
/// objects on the Keycloak policy endpoint, scoped to a particular resource identified
/// by `resourceId`.
///
/// All HTTP requests carry a bearer token obtained from the associated `AuthzTokenManager`.
///
/// > Note: Named `AuthzPolicyResource` to avoid collision with the admin-client's
/// > `PolicyResource` struct which operates in the same Swift module.
///
/// ### Usage
/// ```swift
/// let policy = AuthzPolicyResource(
///     tokenManager: tokenManager,
///     httpClient: client,
///     baseEndpoint: "\(serverConfig.policyEndpoint!)/\(resourceId)",
///     resourceId: resourceId
/// )
/// let created = try await policy.create(permission)
/// ```
public struct AuthzPolicyResource: Sendable {

    // MARK: - Properties

    /// The token manager providing bearer tokens for requests.
    private let tokenManager: AuthzTokenManager

    /// The HTTP client used for making requests.
    private let httpClient: HTTPClient

    /// The base endpoint URL (policyEndpoint/resourceId).
    private let baseEndpoint: String

    /// The resource identifier this policy resource is scoped to.
    public let resourceId: String

    /// JSON encoder for request bodies.
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        return encoder
    }()

    /// JSON decoder for response bodies.
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()

    // MARK: - Initialization

    /// Creates a new `AuthzPolicyResource` scoped to a specific resource.
    ///
    /// - Parameters:
    ///   - tokenManager: The token manager for bearer token acquisition.
    ///   - httpClient: The shared HTTP client for making requests.
    ///   - baseEndpoint: The full policy endpoint URL including the resource ID path segment.
    ///   - resourceId: The resource identifier this instance is scoped to.
    public init(
        tokenManager: AuthzTokenManager,
        httpClient: HTTPClient,
        baseEndpoint: String,
        resourceId: String
    ) {
        self.tokenManager = tokenManager
        self.httpClient = httpClient
        self.baseEndpoint = baseEndpoint
        self.resourceId = resourceId
    }

    // MARK: - Public Methods

    /// Creates a new UMA permission policy for the scoped resource.
    ///
    /// - Parameter policy: The permission representation to create.
    /// - Returns: The created permission representation with server-assigned fields.
    /// - Throws: `AuthzError` on HTTP or encoding/decoding errors.
    public func create(_ policy: UmaPermissionRepresentation) async throws -> UmaPermissionRepresentation {
        let token = try await tokenManager.token()
        let body = try encoder.encode(policy)

        var request = HTTPClientRequest(url: baseEndpoint)
        request.method = .POST
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        let response = try await executeRequest(request)
        return try decoder.decode(UmaPermissionRepresentation.self, from: response)
    }

    /// Updates an existing UMA permission policy.
    ///
    /// The policy's `id` field is used to construct the target URL.
    ///
    /// - Parameter policy: The permission representation with updated fields.
    /// - Throws: `AuthzError` on HTTP or encoding errors, or if the policy has no `id`.
    public func update(_ policy: UmaPermissionRepresentation) async throws {
        guard let policyId = policy.id else {
            throw AuthzError.invalidArgument("Policy must have an id to update")
        }

        let token = try await tokenManager.token()
        let body = try encoder.encode(policy)

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(policyId)")
        request.method = .PUT
        request.headers.add(name: "Authorization", value: "Bearer \(token)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(data: body))

        _ = try await executeRequest(request)
    }

    /// Deletes a UMA permission policy by its identifier.
    ///
    /// - Parameter policyId: The identifier of the policy to delete.
    /// - Throws: `AuthzError` on HTTP errors.
    public func delete(_ policyId: String) async throws {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(policyId)")
        request.method = .DELETE
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        _ = try await executeRequest(request)
    }

    /// Finds UMA permission policies for the scoped resource with optional filters.
    ///
    /// - Parameters:
    ///   - name: Filter by policy name.
    ///   - scope: Filter by scope.
    ///   - first: Index of the first result to return (pagination offset).
    ///   - max: Maximum number of results to return.
    /// - Returns: An array of matching permission representations.
    /// - Throws: `AuthzError` on HTTP or decoding errors.
    public func find(
        name: String? = nil,
        scope: String? = nil,
        first: Int? = nil,
        max: Int? = nil
    ) async throws -> [UmaPermissionRepresentation] {
        let token = try await tokenManager.token()

        var queryItems: [String] = []
        if let name { queryItems.append("name=\(formEncode(name))") }
        if let scope { queryItems.append("scope=\(formEncode(scope))") }
        if let first { queryItems.append("first=\(first)") }
        if let max { queryItems.append("max=\(max)") }

        let url = queryItems.isEmpty ? baseEndpoint : "\(baseEndpoint)?\(queryItems.joined(separator: "&"))"

        var request = HTTPClientRequest(url: url)
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try decoder.decode([UmaPermissionRepresentation].self, from: response)
    }

    /// Finds a UMA permission policy by its identifier.
    ///
    /// - Parameter policyId: The policy identifier.
    /// - Returns: The matching permission representation.
    /// - Throws: `AuthzError` on HTTP or decoding errors.
    public func findById(_ policyId: String) async throws -> UmaPermissionRepresentation {
        let token = try await tokenManager.token()

        var request = HTTPClientRequest(url: "\(baseEndpoint)/\(policyId)")
        request.method = .GET
        request.headers.add(name: "Authorization", value: "Bearer \(token)")

        let response = try await executeRequest(request)
        return try decoder.decode(UmaPermissionRepresentation.self, from: response)
    }

    // MARK: - Private Helpers

    /// Executes an HTTP request and returns the response body as a `ByteBuffer`.
    ///
    /// Validates the response status code and throws an appropriate `AuthzError`
    /// for non-success responses.
    ///
    /// - Parameter request: The HTTP request to execute.
    /// - Returns: The response body as a `ByteBuffer`.
    /// - Throws: `AuthzError` on HTTP errors.
    private func executeRequest(_ request: HTTPClientRequest) async throws -> ByteBuffer {
        let response: HTTPClientResponse
        do {
            response = try await httpClient.execute(request, timeout: .seconds(30))
        } catch {
            throw AuthzError.httpError(status: 0, body: "Network error: \(error.localizedDescription)")
        }

        let status = Int(response.status.code)
        let responseBody: ByteBuffer
        do {
            responseBody = try await response.body.collect(upTo: 1024 * 1024)
        } catch {
            throw AuthzError.invalidResponse("Failed to read response body: \(error.localizedDescription)")
        }

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            if status == 404 {
                throw AuthzError.resourceNotFound(bodyString ?? "Resource not found")
            }
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        return responseBody
    }

    /// Percent-encodes a string for use in URL query parameters.
    ///
    /// - Parameter value: The raw string value.
    /// - Returns: The percent-encoded string safe for query parameters.
    private func formEncode(_ value: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}
