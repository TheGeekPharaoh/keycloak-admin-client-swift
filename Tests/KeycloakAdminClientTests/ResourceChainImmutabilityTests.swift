import Foundation
import Testing
import AsyncHTTPClient
import NIOCore
import NIOPosix
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Property 4: Resource Chain Immutability

/// **Validates: Requirements 6.4, 6.5**
///
/// Property 4: Resource Chain Immutability —
/// For multiple concurrent calls to `client.realm("x").users()` on the same
/// actor, assert that actor-isolated state (token cache, shutdown flag) is
/// unchanged after chain construction. Constructing resource chains must NOT
/// mutate actor state.
@Suite("Property 4: Resource Chain Immutability")
struct ResourceChainImmutabilityTests {

    /// Creates a KeycloakClient configured with clientCredentials grant for testing.
    /// No mock server needed because chain construction should never trigger network calls.
    private func makeTestClient() throws -> (KeycloakClient, HTTPClient) {
        let config = try KeycloakConfiguration(
            serverURL: "http://localhost:8080",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "test-secret",
            grantType: .clientCredentials
        )
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        let client = KeycloakClient(configuration: config, httpClient: httpClient)
        return (client, httpClient)
    }

    /// **Validates: Requirements 6.4, 6.5**
    ///
    /// Constructing resource chains many times does not mutate the token cache.
    /// After calling factory methods extensively, `tokenManager.currentToken`
    /// must still be nil (no network calls triggered by chain construction).
    @Test("Resource chain construction does not trigger token acquisition")
    func chainConstructionDoesNotAcquireToken() async throws {
        let (client, httpClient) = try makeTestClient()

        // Verify token is nil before chain construction
        let tokenBefore = await client.tokenManager.currentToken
        #expect(tokenBefore == nil, "Token should be nil before any operations")

        // Construct resource chains many times
        for i in 0..<100 {
            let realm = await client.realm("realm-\(i)")
            let _ = realm.users()
            let _ = realm.clients()
            let _ = realm.groups()
            let _ = realm.roles()
            let _ = realm.organizations()
            let _ = realm.components()
            let _ = realm.identityProviders()
            let _ = realm.authenticationManagement()
            let _ = realm.attackDetection()
            let _ = realm.userProfile()
            let _ = realm.clientScopes()
            let _ = realm.roleById()
        }

        // Verify token is still nil — no network I/O occurred
        let tokenAfter = await client.tokenManager.currentToken
        #expect(tokenAfter == nil, "Token should remain nil after chain construction — no network calls should occur")

        try await httpClient.shutdown()
    }

    /// **Validates: Requirements 6.4, 6.5**
    ///
    /// Constructing resource chains does not change the shutdown flag.
    /// The client must still be operational after extensive chain construction.
    @Test("Resource chain construction does not affect shutdown state")
    func chainConstructionDoesNotAffectShutdownState() async throws {
        let (client, httpClient) = try makeTestClient()

        // The client should not be shut down initially
        // (ensureNotShutdown is internal and accessible via @testable)
        try await client.ensureNotShutdown()

        // Construct chains extensively
        for _ in 0..<100 {
            let _ = await client.realm("master").users()
            let _ = await client.realm("other").clients()
            let _ = await client.realms()
            let _ = await client.serverInfo()
        }

        // The client must still not be shut down
        try await client.ensureNotShutdown()

        try await httpClient.shutdown()
    }

    /// **Validates: Requirements 6.4, 6.5**
    ///
    /// Concurrent chain construction from multiple tasks does not mutate actor state.
    /// Uses a TaskGroup to launch N parallel tasks, each constructing resource chains.
    /// After all complete, verifies the actor state is unchanged.
    @Test("Concurrent resource chain construction preserves actor state")
    func concurrentChainConstructionPreservesState() async throws {
        let (client, httpClient) = try makeTestClient()

        // Verify initial state
        let tokenBefore = await client.tokenManager.currentToken
        #expect(tokenBefore == nil)

        // Launch many concurrent tasks that all construct chains
        await withTaskGroup(of: Void.self) { group in
            for i in 0..<50 {
                group.addTask {
                    let realm = await client.realm("realm-\(i)")
                    let _ = realm.users()
                    let _ = realm.clients()
                    let _ = realm.groups()
                    let _ = realm.roles()
                    let _ = realm.organizations()
                }
            }
        }

        // Verify state is unchanged after concurrent construction
        let tokenAfter = await client.tokenManager.currentToken
        #expect(tokenAfter == nil, "Token must remain nil after concurrent chain construction")

        // Client must still be operational (not shut down)
        try await client.ensureNotShutdown()

        try await httpClient.shutdown()
    }

    /// **Validates: Requirements 6.4, 6.5**
    ///
    /// Deep chain construction (chaining multiple levels) does not mutate state.
    /// Exercises nested factory methods like `client.realm("x").clients().get("id").authorization().resources()`.
    @Test("Deep chain construction does not mutate actor state")
    func deepChainConstructionDoesNotMutateState() async throws {
        let (client, httpClient) = try makeTestClient()

        let tokenBefore = await client.tokenManager.currentToken
        #expect(tokenBefore == nil)

        // Construct deep chains
        for i in 0..<50 {
            // Users chain
            let realm = await client.realm("realm-\(i)")
            let users = realm.users()
            let _ = users.get("user-\(i)")

            // Clients → authorization → resources chain
            let clients = realm.clients()
            let clientRes = clients.get("client-\(i)")
            let authz = clientRes.authorization()
            let _ = authz.resources()
            let _ = authz.policies()
            let _ = authz.permissions()

            // Groups chain
            let groups = realm.groups()
            let _ = groups.group("group-\(i)")

            // Roles chain
            let roles = realm.roles()
            let _ = roles.get("role-\(i)")

            // Identity providers chain
            let idps = realm.identityProviders()
            let _ = idps.get("idp-\(i)")
        }

        // Verify no state mutation
        let tokenAfter = await client.tokenManager.currentToken
        #expect(tokenAfter == nil, "Token must remain nil after deep chain construction")
        try await client.ensureNotShutdown()

        try await httpClient.shutdown()
    }

    /// **Validates: Requirements 6.4, 6.5**
    ///
    /// Parameterized test: each factory method path is verified independently
    /// to not mutate actor state.
    static let chainPaths: [(String, String)] = [
        ("realm.users", "Users resource"),
        ("realm.clients", "Clients resource"),
        ("realm.groups", "Groups resource"),
        ("realm.roles", "Roles resource"),
        ("realm.organizations", "Organizations resource"),
        ("realm.components", "Components resource"),
        ("realm.identityProviders", "Identity providers resource"),
        ("realm.authenticationManagement", "Authentication management resource"),
        ("realm.attackDetection", "Attack detection resource"),
        ("realm.userProfile", "User profile resource"),
        ("realm.clientScopes", "Client scopes resource"),
        ("realm.roleById", "Role by ID resource"),
        ("realms", "Realms resource"),
        ("serverInfo", "Server info resource"),
    ]

    @Test("Each factory method preserves actor state",
          arguments: chainPaths)
    func eachFactoryMethodPreservesState(path: (String, String)) async throws {
        let (client, httpClient) = try makeTestClient()

        // Verify initial state
        let tokenBefore = await client.tokenManager.currentToken
        #expect(tokenBefore == nil)

        // Call the factory method 100 times
        for _ in 0..<100 {
            switch path.0 {
            case "realm.users":
                let _ = await client.realm("x").users()
            case "realm.clients":
                let _ = await client.realm("x").clients()
            case "realm.groups":
                let _ = await client.realm("x").groups()
            case "realm.roles":
                let _ = await client.realm("x").roles()
            case "realm.organizations":
                let _ = await client.realm("x").organizations()
            case "realm.components":
                let _ = await client.realm("x").components()
            case "realm.identityProviders":
                let _ = await client.realm("x").identityProviders()
            case "realm.authenticationManagement":
                let _ = await client.realm("x").authenticationManagement()
            case "realm.attackDetection":
                let _ = await client.realm("x").attackDetection()
            case "realm.userProfile":
                let _ = await client.realm("x").userProfile()
            case "realm.clientScopes":
                let _ = await client.realm("x").clientScopes()
            case "realm.roleById":
                let _ = await client.realm("x").roleById()
            case "realms":
                let _ = await client.realms()
            case "serverInfo":
                let _ = await client.serverInfo()
            default:
                break
            }
        }

        // Verify state unchanged
        let tokenAfter = await client.tokenManager.currentToken
        #expect(tokenAfter == nil, "Token must remain nil after calling \(path.1) factory method")
        try await client.ensureNotShutdown()

        try await httpClient.shutdown()
    }
}
