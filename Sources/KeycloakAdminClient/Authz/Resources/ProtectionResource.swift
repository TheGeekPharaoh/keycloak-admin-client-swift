import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1

/// Gateway to the UMA Protection API.
///
/// `ProtectionResource` vends sub-resource structs for UMA Resource Registration,
/// Permission Ticket management, and User-Managed Access (UMA) policy operations.
/// It also exposes RPT token introspection directly.
///
/// ### Usage
/// ```swift
/// let protection = await authzClient.protection()
/// let resources = protection.resource()
/// let permissions = protection.permission()
/// let policies = protection.policy(resourceId: "my-resource-id")
/// let introspection = try await protection.introspectRequestingPartyToken(rptString)
/// ```
public struct ProtectionResource: Sendable {

    // MARK: - Dependencies

    /// The token manager providing bearer tokens (PAT) for sub-resource requests.
    let tokenManager: AuthzTokenManager

    /// The shared HTTP client for making requests.
    let httpClient: HTTPClient

    /// The client configuration holding credentials for Basic auth.
    let configuration: AuthzClientConfiguration

    /// The UMA server configuration containing endpoint URLs.
    let serverConfiguration: ServerConfiguration

    // MARK: - Factory Methods

    /// Returns a `ProtectedResource` for UMA Resource Registration CRUD operations.
    ///
    /// The returned struct shares the same token manager, HTTP client, and server
    /// configuration, operating against the resource registration endpoint.
    public func resource() -> ProtectedResource {
        ProtectedResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: serverConfiguration.resourceRegistrationEndpoint ?? ""
        )
    }

    /// Returns a `PermissionResource` for UMA Permission Ticket management.
    ///
    /// The returned struct operates against the UMA permission endpoint.
    public func permission() -> PermissionResource {
        PermissionResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: serverConfiguration.permissionEndpoint ?? ""
        )
    }

    /// Returns an `AuthzPolicyResource` scoped to the given resource for UMA policy management.
    ///
    /// - Parameter resourceId: The ID of the resource to manage policies for.
    /// - Returns: An `AuthzPolicyResource` operating against
    ///   `{policyEndpoint}/{resourceId}`.
    public func policy(resourceId: String) -> AuthzPolicyResource {
        let baseEndpoint: String
        if let policyEndpoint = serverConfiguration.policyEndpoint {
            baseEndpoint = "\(policyEndpoint)/\(resourceId)"
        } else {
            baseEndpoint = ""
        }
        return AuthzPolicyResource(
            tokenManager: tokenManager,
            httpClient: httpClient,
            baseEndpoint: baseEndpoint,
            resourceId: resourceId
        )
    }

    // MARK: - RPT Introspection

    /// Introspects a Requesting Party Token (RPT) to check its validity and permissions.
    ///
    /// Sends a POST request to the introspection endpoint with Basic authentication
    /// using the client credentials (`client_id:client_secret`).
    ///
    /// - Parameter rpt: The RPT string to introspect.
    /// - Returns: A `TokenIntrospectionResponse` indicating whether the token is active
    ///   and what permissions it carries.
    /// - Throws: `AuthzError` if the request fails or the response cannot be decoded.
    public func introspectRequestingPartyToken(_ rpt: String) async throws -> TokenIntrospectionResponse {
        guard let introspectionEndpoint = serverConfiguration.introspectionEndpoint else {
            throw AuthzError.invalidResponse("Server configuration missing introspection endpoint")
        }

        // Build form body: token_type_hint=requesting_party_token&token=<rpt>
        let body = "token_type_hint=requesting_party_token&token=\(formEncode(rpt))"

        // Build Basic auth header: base64(clientId:clientSecret)
        let credentials = "\(configuration.clientId):\(configuration.clientSecret ?? "")"
        guard let credentialData = credentials.data(using: .utf8) else {
            throw AuthzError.invalidArgument("Failed to encode client credentials")
        }
        let base64Credentials = credentialData.base64EncodedString()

        // Build HTTP request
        var request = HTTPClientRequest(url: introspectionEndpoint)
        request.method = .POST
        request.headers.add(name: "Content-Type", value: "application/x-www-form-urlencoded")
        request.headers.add(name: "Authorization", value: "Basic \(base64Credentials)")
        request.body = .bytes(ByteBuffer(string: body))

        // Execute request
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
            throw AuthzError.invalidResponse("Failed to read introspection response body")
        }

        guard (200...299).contains(status) else {
            let bodyString = responseBody.getString(at: responseBody.readerIndex, length: responseBody.readableBytes)
            throw AuthzError.httpError(status: status, body: bodyString)
        }

        // Decode response using snake_case strategy
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(TokenIntrospectionResponse.self, from: responseBody)
        } catch {
            throw AuthzError.invalidResponse("Failed to decode introspection response: \(error.localizedDescription)")
        }
    }

    // MARK: - Private Helpers

    /// Percent-encodes a string for use in `application/x-www-form-urlencoded` bodies.
    private func formEncode(_ value: String) -> String {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }
}
