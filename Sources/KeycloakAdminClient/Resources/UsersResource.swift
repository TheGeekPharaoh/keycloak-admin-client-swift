import AsyncHTTPClient
import NIOHTTP1

public struct UsersResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func create(_ user: UserRepresentation) async throws -> String {
        try await client.executeCreated(.POST, path: basePath, body: user)
    }

    public func search(username: String? = nil, firstName: String? = nil, lastName: String? = nil, email: String? = nil, enabled: Bool? = nil, first: Int? = nil, max: Int? = nil) async throws -> [UserRepresentation] {
        try await client.execute(.GET, path: basePath, queryParams: [
            ("username", username), ("firstName", firstName), ("lastName", lastName),
            ("email", email), ("enabled", enabled.map(String.init)),
            ("first", first.map(String.init)), ("max", max.map(String.init))
        ], as: [UserRepresentation].self)
    }

    public func count() async throws -> Int {
        try await client.execute(.GET, path: "\(basePath)/count", as: Int.self)
    }

    public func get(_ id: String) -> UserResource { UserResource(client: client, basePath: "\(basePath)/\(id)") }
}
