import AsyncHTTPClient
import NIOHTTP1

public struct ResourceScopesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(name: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [ScopeRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("name", name), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [ScopeRepresentation].self)
    }

    public func create(_ scope: ScopeRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: scope) }

    public func get(_ id: String) -> ResourceScopeResource { ResourceScopeResource(client: client, basePath: "\(basePath)/\(id)") }
}

public struct ResourceScopeResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> ScopeRepresentation { try await client.execute(.GET, path: basePath, as: ScopeRepresentation.self) }

    public func update(_ scope: ScopeRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: scope) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
