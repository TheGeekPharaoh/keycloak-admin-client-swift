import Foundation
import Testing
@testable import KeycloakAdminClient
import AsyncHTTPClient

/// Compile-time verification that the full fluent resource chain resolves
/// without type ambiguity. These tests construct the chain objects and verify
/// the intermediate and terminal types are correct. No network calls are made.
///
/// **Validates: Requirements 6.1, 6.2, 6.3, 6.4, 6.5**
@Suite("Fluent Chain Compilation")
struct FluentChainCompileTests {

    /// Helper: creates a `KeycloakClient` with a mock config suitable for
    /// compile-time chain verification (no network needed).
    private func makeClient() throws -> KeycloakClient {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret",
            grantType: .clientCredentials
        )
        return KeycloakClient(configuration: config)
    }

    // MARK: - Chain: client.realm("x").users()

    @Test("client.realm(x).users() resolves to UsersResource")
    func realmUsersChain() async throws {
        let client = try makeClient()

        let realmResource: RealmResource = await client.realm("x")
        let usersResource: UsersResource = realmResource.users()

        // Verify types resolved correctly
        #expect(usersResource.basePath.contains("/users"))

        try await client.shutdown()
    }

    // MARK: - Chain: client.realm("x").clients().get("id").authorization().resources()

    @Test("client.realm(x).clients().get(id).authorization().resources() resolves to ResourcesResource")
    func realmClientsAuthorizationResourcesChain() async throws {
        let client = try makeClient()

        let realmResource: RealmResource = await client.realm("x")
        let clientsResource: ClientsResource = realmResource.clients()
        let clientResource: ClientResource = clientsResource.get("id")
        let authzResource: AuthorizationResource = clientResource.authorization()
        let resourcesResource: ResourcesResource = authzResource.resources()

        // Verify the full path built correctly
        #expect(resourcesResource.basePath.contains("/clients/id/authz/resource-server/resource"))

        try await client.shutdown()
    }

    // MARK: - Chain: client.realm("x").roles().get("admin")

    @Test("client.realm(x).roles().get(admin) resolves to RoleResource")
    func realmRolesGetChain() async throws {
        let client = try makeClient()

        let realmResource: RealmResource = await client.realm("x")
        let rolesResource: RolesResource = realmResource.roles()
        let roleResource: RoleResource = rolesResource.get("admin")

        // Verify the path
        #expect(roleResource.basePath.contains("/roles/admin"))

        try await client.shutdown()
    }

    // MARK: - Chain: client.realms()

    @Test("client.realms() resolves to RealmsResource")
    func realmsChain() async throws {
        let client = try makeClient()

        let realmsResource: RealmsResource = await client.realms()

        // Verify basePath
        #expect(realmsResource.basePath.contains("/admin/realms"))

        try await client.shutdown()
    }

    // MARK: - Chain: client.serverInfo()

    @Test("client.serverInfo() resolves to ServerInfoResource")
    func serverInfoChain() async throws {
        let client = try makeClient()

        let serverInfoResource: ServerInfoResource = await client.serverInfo()

        // Verify basePath
        #expect(serverInfoResource.basePath.contains("/admin/serverinfo"))

        try await client.shutdown()
    }
}
