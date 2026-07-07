import AsyncHTTPClient
import NIOHTTP1

public struct ClientsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(clientId: String? = nil, search: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [ClientRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [("clientId", clientId), ("search", search), ("first", first.map(String.init)), ("max", max.map(String.init))], as: [ClientRepresentation].self)
    }

    public func create(_ c: ClientRepresentation) async throws -> String {
        try await client.executeCreated(.POST, path: basePath, body: c)
    }

    public func get(_ id: String) -> ClientResource { ClientResource(client: client, basePath: "\(basePath)/\(id)") }
}
