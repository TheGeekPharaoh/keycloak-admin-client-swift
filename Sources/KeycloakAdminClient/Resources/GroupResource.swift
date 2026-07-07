import AsyncHTTPClient
import NIOHTTP1

public struct GroupResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> GroupRepresentation {
        try await client.execute(.GET, path: basePath, as: GroupRepresentation.self)
    }

    public func update(_ group: GroupRepresentation) async throws {
        try await client.executeVoid(.PUT, path: basePath, body: group)
    }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }

    public func members(first: Int? = nil, max: Int? = nil) async throws -> [UserRepresentation] {
        try await client.execute(.GET, path: "\(basePath)/members", queryParams: [("first", first.map(String.init)), ("max", max.map(String.init))], as: [UserRepresentation].self)
    }

    public func roles() -> RoleMappingResource { RoleMappingResource(client: client, basePath: "\(basePath)/role-mappings") }
}
