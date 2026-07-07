import AsyncHTTPClient
import NIOHTTP1

public struct ProtocolMappersResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func getMappers() async throws -> [ProtocolMapperRepresentation] { try await client.execute(.GET, path: "\(basePath)/models", as: [ProtocolMapperRepresentation].self) }

    public func createMapper(_ mapper: ProtocolMapperRepresentation) async throws -> String { try await client.executeCreated(.POST, path: "\(basePath)/models", body: mapper) }
}
