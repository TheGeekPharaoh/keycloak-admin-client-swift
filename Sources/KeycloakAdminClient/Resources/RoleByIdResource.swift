import AsyncHTTPClient
import NIOHTTP1

public struct RoleByIdResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func getRole(_ id: String) async throws -> RoleRepresentation { try await client.execute(.GET, path: "\(basePath)/\(id)", as: RoleRepresentation.self) }

    public func updateRole(_ id: String, _ role: RoleRepresentation) async throws { try await client.executeVoid(.PUT, path: "\(basePath)/\(id)", body: role) }

    public func deleteRole(_ id: String) async throws { try await client.executeVoid(.DELETE, path: "\(basePath)/\(id)") }
}
