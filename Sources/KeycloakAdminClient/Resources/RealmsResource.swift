import AsyncHTTPClient
import NIOHTTP1

public struct RealmsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll() async throws -> [RealmRepresentation] {
        try await client.execute(.GET, path: basePath, as: [RealmRepresentation].self)
    }

    public func create(_ realm: RealmRepresentation) async throws {
        try await client.executeVoid(.POST, path: basePath, body: realm)
    }

    public func realm(_ name: String) -> RealmResource {
        RealmResource(client: client, basePath: "\(basePath)/\(name)")
    }
}
