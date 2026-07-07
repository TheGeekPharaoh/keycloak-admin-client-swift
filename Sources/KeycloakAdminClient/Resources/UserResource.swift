import AsyncHTTPClient
import NIOHTTP1

public struct UserResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> UserRepresentation {
        try await client.execute(.GET, path: basePath, as: UserRepresentation.self)
    }

    public func update(_ user: UserRepresentation) async throws {
        try await client.executeVoid(.PUT, path: basePath, body: user)
    }

    public func delete() async throws {
        try await client.executeVoid(.DELETE, path: basePath)
    }

    public func resetPassword(_ credential: CredentialRepresentation) async throws {
        try await client.executeVoid(.PUT, path: "\(basePath)/reset-password", body: credential)
    }

    public func joinGroup(_ groupId: String) async throws {
        try await client.executeVoid(.PUT, path: "\(basePath)/groups/\(groupId)")
    }

    public func leaveGroup(_ groupId: String) async throws {
        try await client.executeVoid(.DELETE, path: "\(basePath)/groups/\(groupId)")
    }

    public func groups() async throws -> [GroupRepresentation] {
        try await client.execute(.GET, path: "\(basePath)/groups", as: [GroupRepresentation].self)
    }

    public func roles() -> RoleMappingResource { RoleMappingResource(client: client, basePath: "\(basePath)/role-mappings") }
}
