import AsyncHTTPClient
import NIOHTTP1

public struct ResourcesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(name: String? = nil, type: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [ResourceRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("name", name), ("type", type), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [ResourceRepresentation].self)
    }

    public func create(_ resource: ResourceRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: resource) }

    public func get(_ id: String) -> ResourceResource { ResourceResource(client: client, basePath: "\(basePath)/\(id)") }
}

public struct ResourceResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> ResourceRepresentation { try await client.execute(.GET, path: basePath, as: ResourceRepresentation.self) }

    public func update(_ resource: ResourceRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: resource) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
