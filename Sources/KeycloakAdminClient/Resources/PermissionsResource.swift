import AsyncHTTPClient
import NIOHTTP1

public struct PermissionsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func resource() -> ResourcePermissionsResource { ResourcePermissionsResource(client: client, basePath: "\(basePath)/resource") }

    public func scope() -> ScopePermissionsResource { ScopePermissionsResource(client: client, basePath: "\(basePath)/scope") }
}

public struct ResourcePermissionsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(name: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [ResourcePermissionRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("name", name), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [ResourcePermissionRepresentation].self)
    }

    public func create(_ permission: ResourcePermissionRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: permission) }
}

public struct ScopePermissionsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(name: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [ScopePermissionRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("name", name), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [ScopePermissionRepresentation].self)
    }

    public func create(_ permission: ScopePermissionRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: permission) }
}
