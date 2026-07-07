import AsyncHTTPClient
import NIOHTTP1

public struct IdentityProviderResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> IdentityProviderRepresentation { try await client.execute(.GET, path: basePath, as: IdentityProviderRepresentation.self) }

    public func update(_ idp: IdentityProviderRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: idp) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }
}
