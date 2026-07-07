import AsyncHTTPClient
import NIOHTTP1

public struct AuthorizationResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func exportSettings() async throws -> ResourceServerRepresentation { try await client.execute(.GET, path: basePath, as: ResourceServerRepresentation.self) }

    public func resources() -> ResourcesResource { ResourcesResource(client: client, basePath: "\(basePath)/resource") }

    public func scopes() -> ResourceScopesResource { ResourceScopesResource(client: client, basePath: "\(basePath)/scope") }

    public func policies() -> PoliciesResource { PoliciesResource(client: client, basePath: "\(basePath)/policy") }

    public func permissions() -> PermissionsResource { PermissionsResource(client: client, basePath: "\(basePath)/permission") }
}
