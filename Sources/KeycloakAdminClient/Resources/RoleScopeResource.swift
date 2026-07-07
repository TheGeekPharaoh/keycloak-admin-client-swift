import AsyncHTTPClient
import NIOHTTP1

public struct RoleScopeResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func listAll() async throws -> [RoleRepresentation] { try await client.execute(.GET, path: basePath, as: [RoleRepresentation].self) }

    public func listAvailable() async throws -> [RoleRepresentation] { try await client.execute(.GET, path: "\(basePath)/available", as: [RoleRepresentation].self) }

    public func listEffective() async throws -> [RoleRepresentation] { try await client.execute(.GET, path: "\(basePath)/composite", as: [RoleRepresentation].self) }

    public func add(_ roles: [RoleRepresentation]) async throws { try await client.executeVoid(.POST, path: basePath, body: roles) }

    public func remove(_ roles: [RoleRepresentation]) async throws { try await client.executeVoid(.DELETE, path: basePath, body: roles) }
}
