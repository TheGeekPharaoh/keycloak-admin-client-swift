import AsyncHTTPClient
import NIOHTTP1

public struct OrganizationsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(search: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [OrganizationRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("search", search), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [OrganizationRepresentation].self)
    }

    public func create(_ org: OrganizationRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: org) }

    public func get(_ id: String) -> OrganizationResource { OrganizationResource(client: client, basePath: "\(basePath)/\(id)") }
}

public struct OrganizationResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> OrganizationRepresentation { try await client.execute(.GET, path: basePath, as: OrganizationRepresentation.self) }

    public func update(_ org: OrganizationRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: org) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
