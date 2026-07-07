import AsyncHTTPClient
import NIOHTTP1

public struct RealmResource: Sendable {
    let client: KeycloakClient
    let basePath: String

    public func toRepresentation() async throws -> RealmRepresentation {
        try await client.execute(.GET, path: basePath, as: RealmRepresentation.self)
    }

    public func update(_ realm: RealmRepresentation) async throws {
        try await client.executeVoid(.PUT, path: basePath, body: realm)
    }

    public func delete() async throws {
        try await client.executeVoid(.DELETE, path: basePath)
    }

    public func partialImport(_ rep: PartialImportRepresentation) async throws {
        try await client.executeVoid(.POST, path: "\(basePath)/partialImport", body: rep)
    }

    // Factory methods
    public func users() -> UsersResource { UsersResource(client: client, basePath: "\(basePath)/users") }
    public func clients() -> ClientsResource { ClientsResource(client: client, basePath: "\(basePath)/clients") }
    public func clientScopes() -> ClientScopesResource { ClientScopesResource(client: client, basePath: "\(basePath)/client-scopes") }
    public func groups() -> GroupsResource { GroupsResource(client: client, basePath: "\(basePath)/groups") }
    public func roles() -> RolesResource { RolesResource(client: client, basePath: "\(basePath)/roles") }
    public func roleById() -> RoleByIdResource { RoleByIdResource(client: client, basePath: "\(basePath)/roles-by-id") }
    public func identityProviders() -> IdentityProvidersResource { IdentityProvidersResource(client: client, basePath: "\(basePath)/identity-provider/instances") }
    public func organizations() -> OrganizationsResource { OrganizationsResource(client: client, basePath: "\(basePath)/organizations") }
    public func components() -> ComponentsResource { ComponentsResource(client: client, basePath: "\(basePath)/components") }
    public func authenticationManagement() -> AuthenticationManagementResource { AuthenticationManagementResource(client: client, basePath: "\(basePath)/authentication") }
    public func attackDetection() -> AttackDetectionResource { AttackDetectionResource(client: client, basePath: "\(basePath)/attack-detection/brute-force") }
    public func userProfile() -> UserProfileResource { UserProfileResource(client: client, basePath: "\(basePath)/users/profile") }
}
