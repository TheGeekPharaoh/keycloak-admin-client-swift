import Foundation
import Testing
@testable import KeycloakAdminClient

/// Integration tests that exercise real Keycloak Admin API operations.
///
/// These tests are **gated by environment variables** and will be skipped
/// unless a live Keycloak instance is available. Set the following env vars:
///
/// - `KEYCLOAK_TEST_URL` — base URL of the Keycloak server (e.g. `http://localhost:8080`)
/// - `KEYCLOAK_REALM` — the realm used for authentication (defaults to `master`)
/// - `KEYCLOAK_CLIENT_ID` — client ID with admin privileges (defaults to `admin-cli`)
/// - `KEYCLOAK_CLIENT_SECRET` — client secret for the service account
///
/// Example:
/// ```bash
/// KEYCLOAK_TEST_URL=http://localhost:8080 \
/// KEYCLOAK_CLIENT_SECRET=my-secret \
/// swift test --filter IntegrationTests
/// ```
///
/// _Requirements: 3.1, 4.1, 4.2_
@Suite("Integration Tests")
struct IntegrationTests {

    // MARK: - Environment helpers

    private static var baseURL: String? {
        ProcessInfo.processInfo.environment["KEYCLOAK_TEST_URL"]
    }

    private static var realm: String {
        ProcessInfo.processInfo.environment["KEYCLOAK_REALM"] ?? "master"
    }

    private static var clientId: String {
        ProcessInfo.processInfo.environment["KEYCLOAK_CLIENT_ID"] ?? "admin-cli"
    }

    private static var clientSecret: String? {
        ProcessInfo.processInfo.environment["KEYCLOAK_CLIENT_SECRET"]
    }

    /// Creates a configured `KeycloakClient` from environment variables,
    /// or returns `nil` if the required env vars are not set.
    private static func makeClient() throws -> KeycloakClient? {
        guard let baseURL = baseURL else { return nil }

        let config = try KeycloakConfiguration(
            serverURL: baseURL,
            realm: realm,
            clientId: clientId,
            clientSecret: clientSecret,
            grantType: .clientCredentials
        )
        return KeycloakClient(configuration: config)
    }

    // MARK: - Test: Server Info

    @Test("serverInfo returns non-nil systemInfo")
    func serverInfoReturnsSystemInfo() async throws {
        guard let client = try IntegrationTests.makeClient() else {
            return // Skip: KEYCLOAK_TEST_URL not set
        }
        defer { Task { try? await client.shutdown() } }

        let serverInfoResource = await client.serverInfo()
        let info = try await serverInfoResource.getInfo()
        #expect(info.systemInfo != nil, "Expected systemInfo to be non-nil from a running Keycloak server")
    }

    // MARK: - Test: Full lifecycle (create realm → create user → search → assign role → delete)

    @Test("full lifecycle: realm → user → role assignment → cleanup")
    func fullLifecycle() async throws {
        guard let client = try IntegrationTests.makeClient() else {
            return // Skip: KEYCLOAK_TEST_URL not set
        }
        defer { Task { try? await client.shutdown() } }

        let testRealmName = "swift-integration-test-\(UUID().uuidString.prefix(8).lowercased())"

        // 1. Create a test realm
        let realmsResource = await client.realms()
        let realmRep = RealmRepresentation(realm: testRealmName, enabled: true)
        try await realmsResource.create(realmRep)

        // Use a do/catch to ensure cleanup (realm deletion) always runs
        do {
            let realmResource = await client.realm(testRealmName)

            // 2. Create a user in the test realm
            let userRep = UserRepresentation(
                username: "testuser-\(UUID().uuidString.prefix(8).lowercased())",
                enabled: true
            )
            let userId = try await realmResource.users().create(userRep)
            #expect(!userId.isEmpty, "Expected a non-empty user ID from create")

            // 3. Search for the user by username
            let searchResults = try await realmResource.users().search(username: userRep.username)
            #expect(searchResults.contains(where: { $0.id == userId }),
                    "Expected search results to contain the created user")

            // 4. Assign a realm role to the user
            // First, list available realm-level roles for the user
            let userResource = realmResource.users().get(userId)
            let availableRoles = try await userResource.roles().realmLevel().listAvailable()

            // Pick the first available role (every realm has at least default roles)
            if let roleToAssign = availableRoles.first {
                try await userResource.roles().realmLevel().add([roleToAssign])

                // Verify the role was assigned
                let assignedRoles = try await userResource.roles().realmLevel().listAll()
                #expect(assignedRoles.contains(where: { $0.name == roleToAssign.name }),
                        "Expected the assigned role to appear in the user's realm roles")
            }

            // 5. Delete the realm (cleanup)
            try await realmResource.delete()
        } catch {
            // Ensure realm is deleted even if test assertions fail
            let cleanupRealm = await client.realm(testRealmName)
            try? await cleanupRealm.delete()
            throw error
        }
    }
}
