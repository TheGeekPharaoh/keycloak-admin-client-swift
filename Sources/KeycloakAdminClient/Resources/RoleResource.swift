import AsyncHTTPClient
import NIOHTTP1

public struct RoleResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> RoleRepresentation { try await client.execute(.GET, path: basePath, as: RoleRepresentation.self) }

    public func update(_ role: RoleRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: role) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }

    public func getComposites() async throws -> [RoleRepresentation] { try await client.execute(.GET, path: "\(basePath)/composites", as: [RoleRepresentation].self) }

    public func addComposites(_ roles: [RoleRepresentation]) async throws { try await client.executeVoid(.POST, path: "\(basePath)/composites", body: roles) }

    public func deleteComposites(_ roles: [RoleRepresentation]) async throws { try await client.executeVoid(.DELETE, path: "\(basePath)/composites", body: roles) }
}
