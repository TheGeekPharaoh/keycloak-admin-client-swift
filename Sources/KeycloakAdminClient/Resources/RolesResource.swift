import AsyncHTTPClient
import NIOHTTP1

public struct RolesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func list(first: Int? = nil, max: Int? = nil, search: String? = nil) async throws -> [RoleRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("first", first.map(String.init)), ("max", max.map(String.init)), ("search", search)], as: [RoleRepresentation].self)
    }

    public func create(_ role: RoleRepresentation) async throws { try await client.executeVoid(.POST, path: basePath, body: role) }

    public func get(_ roleName: String) -> RoleResource { RoleResource(client: client, basePath: "\(basePath)/\(roleName)") }
}
