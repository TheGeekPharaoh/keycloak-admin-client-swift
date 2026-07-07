import AsyncHTTPClient
import NIOHTTP1

public struct UserProfileResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func get() async throws -> [String: String] { try await client.execute(.GET, path: basePath, as: [String: String].self) }
}
