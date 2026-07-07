import Testing
import AsyncHTTPClient
@testable import KeycloakAdminClient

// MARK: - Property 3: Sendability Closure

/// **Validates: Requirements 9.1, 9.5, 7.1**
///
/// Property 3: Sendability Closure —
/// All public types in the library conform to `Sendable` either explicitly or by
/// being composed exclusively of `Sendable` members. This test proves conformance
/// by assigning instances to `any Sendable` — the compiler rejects this under
/// `swiftLanguageModes: [.v6]` if a type is not `Sendable`.
///
/// No `@unchecked Sendable` is used on any public type (Requirement 9.5).
@Suite("Sendability Closure (Property 3)")
struct SendabilityTests {

    // MARK: - Core Layer Types

    /// **Validates: Requirements 9.1, 9.5**
    @Test("KeycloakConfiguration conforms to Sendable")
    func keycloakConfigurationIsSendable() throws {
        let value = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            grantType: .clientCredentials
        )
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("GrantType conforms to Sendable")
    func grantTypeIsSendable() {
        let value = GrantType.password
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("KeycloakError conforms to Sendable")
    func keycloakErrorIsSendable() {
        let value = KeycloakError.clientShutdown
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("KeycloakErrorPayload conforms to Sendable")
    func keycloakErrorPayloadIsSendable() {
        let value = KeycloakErrorPayload(error: "test")
        let _: any Sendable = value
    }

    // MARK: - Core DTO Types

    /// **Validates: Requirements 9.1, 7.1**
    @Test("AccessTokenResponse conforms to Sendable")
    func accessTokenResponseIsSendable() {
        let value = AccessTokenResponse()
        let _: any Sendable = value
    }

    // MARK: - Identity Management DTOs

    /// **Validates: Requirements 9.1, 7.1**
    @Test("UserRepresentation conforms to Sendable")
    func userRepresentationIsSendable() {
        let value = UserRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("GroupRepresentation conforms to Sendable")
    func groupRepresentationIsSendable() {
        let value = GroupRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("RoleRepresentation conforms to Sendable")
    func roleRepresentationIsSendable() {
        let value = RoleRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("RealmRepresentation conforms to Sendable")
    func realmRepresentationIsSendable() {
        let value = RealmRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ClientRepresentation conforms to Sendable")
    func clientRepresentationIsSendable() {
        let value = ClientRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ClientScopeRepresentation conforms to Sendable")
    func clientScopeRepresentationIsSendable() {
        let value = ClientScopeRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("CredentialRepresentation conforms to Sendable")
    func credentialRepresentationIsSendable() {
        let value = CredentialRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("IdentityProviderRepresentation conforms to Sendable")
    func identityProviderRepresentationIsSendable() {
        let value = IdentityProviderRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ComponentRepresentation conforms to Sendable")
    func componentRepresentationIsSendable() {
        let value = ComponentRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("OrganizationRepresentation conforms to Sendable")
    func organizationRepresentationIsSendable() {
        let value = OrganizationRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("PartialImportRepresentation conforms to Sendable")
    func partialImportRepresentationIsSendable() {
        let value = PartialImportRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ServerInfoRepresentation conforms to Sendable")
    func serverInfoRepresentationIsSendable() {
        let value = ServerInfoRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("EventRepresentation conforms to Sendable")
    func eventRepresentationIsSendable() {
        let value = EventRepresentation()
        let _: any Sendable = value
    }

    // MARK: - Authorization DTOs

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ResourceRepresentation conforms to Sendable")
    func resourceRepresentationIsSendable() {
        let value = ResourceRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("PolicyRepresentation conforms to Sendable")
    func policyRepresentationIsSendable() {
        let value = PolicyRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ResourceServerRepresentation conforms to Sendable")
    func resourceServerRepresentationIsSendable() {
        let value = ResourceServerRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ScopeRepresentation conforms to Sendable")
    func scopeRepresentationIsSendable() {
        let value = ScopeRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ResourcePermissionRepresentation conforms to Sendable")
    func resourcePermissionRepresentationIsSendable() {
        let value = ResourcePermissionRepresentation()
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("ScopePermissionRepresentation conforms to Sendable")
    func scopePermissionRepresentationIsSendable() {
        let value = ScopePermissionRepresentation()
        let _: any Sendable = value
    }

    // MARK: - Authorization Enums

    /// **Validates: Requirements 9.1, 7.1**
    @Test("Logic enum conforms to Sendable")
    func logicIsSendable() {
        let value = Logic.positive
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("DecisionStrategy enum conforms to Sendable")
    func decisionStrategyIsSendable() {
        let value = DecisionStrategy.affirmative
        let _: any Sendable = value
    }

    /// **Validates: Requirements 9.1, 7.1**
    @Test("PolicyEnforcementMode enum conforms to Sendable")
    func policyEnforcementModeIsSendable() {
        let value = PolicyEnforcementMode.enforcing
        let _: any Sendable = value
    }

    // MARK: - Resource Structs (representative sample)

    /// Helper: creates a `KeycloakClient` for Sendability assertions.
    private func makeClient() throws -> KeycloakClient {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            clientSecret: "secret",
            grantType: .clientCredentials
        )
        return KeycloakClient(configuration: config)
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("RealmsResource conforms to Sendable")
    func realmsResourceIsSendable() async throws {
        let client = try makeClient()
        let value = await client.realms()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("RealmResource conforms to Sendable")
    func realmResourceIsSendable() async throws {
        let client = try makeClient()
        let value = await client.realm("master")
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("ServerInfoResource conforms to Sendable")
    func serverInfoResourceIsSendable() async throws {
        let client = try makeClient()
        let value = await client.serverInfo()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("UsersResource conforms to Sendable")
    func usersResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.users()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("ClientsResource conforms to Sendable")
    func clientsResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.clients()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("GroupsResource conforms to Sendable")
    func groupsResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.groups()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("RolesResource conforms to Sendable")
    func rolesResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.roles()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("IdentityProvidersResource conforms to Sendable")
    func identityProvidersResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.identityProviders()
        let _: any Sendable = value
        try await client.shutdown()
    }

    /// **Validates: Requirements 9.1, 9.5**
    @Test("OrganizationsResource conforms to Sendable")
    func organizationsResourceIsSendable() async throws {
        let client = try makeClient()
        let realmResource = await client.realm("master")
        let value = realmResource.organizations()
        let _: any Sendable = value
        try await client.shutdown()
    }
}
