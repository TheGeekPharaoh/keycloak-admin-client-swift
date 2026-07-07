import AsyncHTTPClient
import NIOHTTP1

public struct AuthenticationManagementResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func getFlows() async throws -> [AuthenticationFlowRepresentation] { try await client.execute(.GET, path: "\(basePath)/flows", as: [AuthenticationFlowRepresentation].self) }

    public func createFlow(_ flow: AuthenticationFlowRepresentation) async throws { try await client.executeVoid(.POST, path: "\(basePath)/flows", body: flow) }

    public func deleteFlow(_ id: String) async throws { try await client.executeVoid(.DELETE, path: "\(basePath)/flows/\(id)") }

    public func getRequiredActions() async throws -> [RequiredActionProviderRepresentation] { try await client.execute(.GET, path: "\(basePath)/required-actions", as: [RequiredActionProviderRepresentation].self) }
}
