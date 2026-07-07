import AsyncHTTPClient
import NIOHTTP1

public struct ClientResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> ClientRepresentation {
        try await client.execute(.GET, path: basePath, as: ClientRepresentation.self)
    }

    public func update(_ c: ClientRepresentation) async throws { try await client.executeVoid(.PUT, path: basePath, body: c) }

    public func delete() async throws { try await client.executeVoid(.DELETE, path: basePath) }

    public func roles() -> RolesResource { RolesResource(client: client, basePath: "\(basePath)/roles") }

    public func authorization() -> AuthorizationResource { AuthorizationResource(client: client, basePath: "\(basePath)/authz/resource-server") }

    public func protocolMappers() -> ProtocolMappersResource { ProtocolMappersResource(client: client, basePath: "\(basePath)/protocol-mappers") }
}
