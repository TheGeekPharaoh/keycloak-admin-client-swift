import AsyncHTTPClient
import NIOHTTP1

public struct ClientScopeResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> ClientScopeRepresentation { try await client.execute(.GET, path: basePath, as: ClientScopeRepresentation.self) }

    public func update(_ scope: ClientScopeRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: scope) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
