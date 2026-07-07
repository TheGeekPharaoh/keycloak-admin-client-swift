import AsyncHTTPClient
import NIOHTTP1

public struct ComponentsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(parent: String? = nil, type: String? = nil, name: String? = nil) async throws -> [ComponentRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("parent", parent), ("type", type), ("name", name)], as: [ComponentRepresentation].self)
    }

    public func create(_ comp: ComponentRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: comp) }

    public func get(_ id: String) -> ComponentResource { ComponentResource(client: client, basePath: "\(basePath)/\(id)") }
}

public struct ComponentResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> ComponentRepresentation { try await client.execute(.GET, path: basePath, as: ComponentRepresentation.self) }

    public func update(_ comp: ComponentRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: comp) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
