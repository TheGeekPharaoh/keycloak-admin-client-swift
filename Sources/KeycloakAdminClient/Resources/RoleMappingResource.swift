import AsyncHTTPClient
import NIOHTTP1

public struct RoleMappingResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func getAll() async throws -> MappingsRepresentation { try await client.execute(.GET, path: basePath, as: MappingsRepresentation.self) }

    public func realmLevel() -> RoleScopeResource { RoleScopeResource(client: client, basePath: "\(basePath)/realm") }

    public func clientLevel(_ clientId: String) -> RoleScopeResource { RoleScopeResource(client: client, basePath: "\(basePath)/clients/\(clientId)") }
}
