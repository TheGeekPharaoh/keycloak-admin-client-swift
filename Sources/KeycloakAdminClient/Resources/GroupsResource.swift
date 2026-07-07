import AsyncHTTPClient
import NIOHTTP1

public struct GroupsResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll(search: String? = nil, first: Int? = nil, max: Int? = nil) async throws -> [GroupRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [
            ("search", search), ("first", first.map(String.init)), ("max", max.map(String.init))
        ], as: [GroupRepresentation].self)
    }

    public func create(_ group: GroupRepresentation) async throws -> String {
        try await client.executeCreated(.POST, path: basePath, body: group)
    }

    public func group(_ id: String) -> GroupResource { GroupResource(client: client, basePath: "\(basePath)/\(id)") }
}
