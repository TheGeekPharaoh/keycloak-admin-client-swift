import AsyncHTTPClient
import NIOHTTP1

public struct ServerInfoResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func getInfo() async throws -> ServerInfoRepresentation {
        try await client.execute(.GET, path: basePath, as: ServerInfoRepresentation.self)
    }
}
