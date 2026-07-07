import AsyncHTTPClient
import NIOHTTP1

public struct IdentityProvidersResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func findAll() async throws -> [IdentityProviderRepresentation] { try await client.execute(.GET, path: basePath, as: [IdentityProviderRepresentation].self) }

    public func create(_ idp: IdentityProviderRepresentation) async throws -> String { try await client.executeCreated(.POST, path: basePath, body: idp) }

    public func get(_ alias: String) -> IdentityProviderResource { IdentityProviderResource(client: client, basePath: "\(basePath)/\(alias)") }
}
