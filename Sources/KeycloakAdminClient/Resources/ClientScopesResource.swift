import AsyncHTTPClient
import NIOHTTP1

public struct ClientScopesResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll() async throws -> [ClientScopeRepresentation] { try await client.execute(.GET, path: basePath, as: [ClientScopeRepresentation].self) }

    public func create(_ scope: ClientScopeRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: scope) }

    public func get(_ id: String) -> ClientScopeResource { ClientScopeResource(client: client, basePath: "\(basePath)/\(id)") }
}
