import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Test Payloads

/// Represents a valid UMA discovery JSON payload for testing ServerConfiguration decoding.
private struct UMADiscoveryPayload: Sendable, CustomTestStringConvertible {
    let name: String
    let json: String

    var testDescription: String { name }
}

/// A collection of valid UMA discovery JSON payloads with varied structures.
/// All contain the 4 required fields: token_endpoint, permission_endpoint,
/// resource_registration_endpoint, policy_endpoint.
fileprivate let validDiscoveryPayloads: [UMADiscoveryPayload] = [
    // 1. Minimal payload with only the 4 required fields
    UMADiscoveryPayload(
        name: "Minimal - only 4 required fields",
        json: """
        {
            "token_endpoint": "https://keycloak.example.com/realms/myrealm/protocol/openid-connect/token",
            "permission_endpoint": "https://keycloak.example.com/realms/myrealm/authz/protection/permission",
            "resource_registration_endpoint": "https://keycloak.example.com/realms/myrealm/authz/protection/resource_set",
            "policy_endpoint": "https://keycloak.example.com/realms/myrealm/authz/protection/uma-policy"
        }
        """
    ),

    // 2. Full payload with all 14 fields
    UMADiscoveryPayload(
        name: "Full payload - all 14 fields",
        json: """
        {
            "issuer": "https://auth.production.io/realms/prod",
            "authorization_endpoint": "https://auth.production.io/realms/prod/protocol/openid-connect/auth",
            "token_endpoint": "https://auth.production.io/realms/prod/protocol/openid-connect/token",
            "introspection_endpoint": "https://auth.production.io/realms/prod/protocol/openid-connect/token/introspect",
            "userinfo_endpoint": "https://auth.production.io/realms/prod/protocol/openid-connect/userinfo",
            "end_session_endpoint": "https://auth.production.io/realms/prod/protocol/openid-connect/logout",
            "jwks_uri": "https://auth.production.io/realms/prod/protocol/openid-connect/certs",
            "grant_types_supported": ["authorization_code", "client_credentials", "urn:ietf:params:oauth:grant-type:uma-ticket"],
            "response_types_supported": ["code", "token"],
            "subject_types_supported": ["public", "pairwise"],
            "scopes_supported": ["openid", "profile", "email", "uma_protection"],
            "resource_registration_endpoint": "https://auth.production.io/realms/prod/authz/protection/resource_set",
            "permission_endpoint": "https://auth.production.io/realms/prod/authz/protection/permission",
            "policy_endpoint": "https://auth.production.io/realms/prod/authz/protection/uma-policy"
        }
        """
    ),

    // 3. Payload with extra unknown fields (should still decode fine)
    UMADiscoveryPayload(
        name: "Extra unknown fields present",
        json: """
        {
            "token_endpoint": "https://sso.internal.corp/realms/employees/protocol/openid-connect/token",
            "permission_endpoint": "https://sso.internal.corp/realms/employees/authz/protection/permission",
            "resource_registration_endpoint": "https://sso.internal.corp/realms/employees/authz/protection/resource_set",
            "policy_endpoint": "https://sso.internal.corp/realms/employees/authz/protection/uma-policy",
            "revocation_endpoint": "https://sso.internal.corp/realms/employees/protocol/openid-connect/revoke",
            "device_authorization_endpoint": "https://sso.internal.corp/realms/employees/protocol/openid-connect/auth/device",
            "registration_endpoint": "https://sso.internal.corp/realms/employees/clients-registrations/openid-connect",
            "token_endpoint_auth_methods_supported": ["client_secret_basic", "client_secret_post", "private_key_jwt"],
            "custom_extension_field": "some-value"
        }
        """
    ),

    // 4. Different server URL and realm name (localhost development)
    UMADiscoveryPayload(
        name: "Localhost development server",
        json: """
        {
            "issuer": "http://localhost:8080/realms/dev",
            "token_endpoint": "http://localhost:8080/realms/dev/protocol/openid-connect/token",
            "permission_endpoint": "http://localhost:8080/realms/dev/authz/protection/permission",
            "resource_registration_endpoint": "http://localhost:8080/realms/dev/authz/protection/resource_set",
            "policy_endpoint": "http://localhost:8080/realms/dev/authz/protection/uma-policy",
            "jwks_uri": "http://localhost:8080/realms/dev/protocol/openid-connect/certs"
        }
        """
    ),

    // 5. Different realm with path-based routing
    UMADiscoveryPayload(
        name: "Path-based routing with complex realm name",
        json: """
        {
            "issuer": "https://idp.example.org/auth/realms/my-organization-realm-v2",
            "token_endpoint": "https://idp.example.org/auth/realms/my-organization-realm-v2/protocol/openid-connect/token",
            "authorization_endpoint": "https://idp.example.org/auth/realms/my-organization-realm-v2/protocol/openid-connect/auth",
            "permission_endpoint": "https://idp.example.org/auth/realms/my-organization-realm-v2/authz/protection/permission",
            "resource_registration_endpoint": "https://idp.example.org/auth/realms/my-organization-realm-v2/authz/protection/resource_set",
            "policy_endpoint": "https://idp.example.org/auth/realms/my-organization-realm-v2/authz/protection/uma-policy",
            "grant_types_supported": ["client_credentials"],
            "scopes_supported": ["openid"]
        }
        """
    ),

    // 6. Payload with only arrays populated alongside the 4 required fields
    UMADiscoveryPayload(
        name: "Required fields plus array-only extras",
        json: """
        {
            "token_endpoint": "https://keycloak.cloud.test/realms/staging/protocol/openid-connect/token",
            "permission_endpoint": "https://keycloak.cloud.test/realms/staging/authz/protection/permission",
            "resource_registration_endpoint": "https://keycloak.cloud.test/realms/staging/authz/protection/resource_set",
            "policy_endpoint": "https://keycloak.cloud.test/realms/staging/authz/protection/uma-policy",
            "grant_types_supported": ["authorization_code", "implicit", "client_credentials", "refresh_token", "password", "urn:ietf:params:oauth:grant-type:uma-ticket"],
            "response_types_supported": ["code", "none", "id_token", "token", "id_token token", "code id_token", "code token", "code id_token token"],
            "subject_types_supported": ["public"],
            "scopes_supported": ["openid", "profile", "email", "address", "phone", "offline_access", "roles", "web-origins", "microprofile-jwt", "uma_protection"]
        }
        """
    )
]

// MARK: - Property Test: ServerConfiguration Decoding (Property 5 extended)

/// **Validates: Requirements 1.1**
///
/// Property 5 (extended): ServerConfiguration decoded from any valid UMA discovery JSON
/// always has non-nil `tokenEndpoint`, `permissionEndpoint`, `resourceRegistrationEndpoint`,
/// and `policyEndpoint`.
@Suite("ServerConfiguration Decoding - Property 5 (extended)")
struct ServerConfigurationDecodingTests {

    @Test("Valid UMA discovery JSON always decodes with non-nil required endpoints",
          arguments: validDiscoveryPayloads)
    fileprivate func validPayloadDecodesRequiredFields(payload: UMADiscoveryPayload) throws {
        let data = Data(payload.json.utf8)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let config = try decoder.decode(ServerConfiguration.self, from: data)

        #expect(config.tokenEndpoint != nil,
                "tokenEndpoint should be non-nil for payload: \(payload.name)")
        #expect(config.permissionEndpoint != nil,
                "permissionEndpoint should be non-nil for payload: \(payload.name)")
        #expect(config.resourceRegistrationEndpoint != nil,
                "resourceRegistrationEndpoint should be non-nil for payload: \(payload.name)")
        #expect(config.policyEndpoint != nil,
                "policyEndpoint should be non-nil for payload: \(payload.name)")
    }

    @Test("Valid UMA discovery JSON decodes required fields with correct values",
          arguments: validDiscoveryPayloads)
    fileprivate func validPayloadDecodesCorrectValues(payload: UMADiscoveryPayload) throws {
        let data = Data(payload.json.utf8)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let config = try decoder.decode(ServerConfiguration.self, from: data)

        // All required fields should be non-empty strings
        #expect(config.tokenEndpoint?.isEmpty == false,
                "tokenEndpoint should be non-empty for payload: \(payload.name)")
        #expect(config.permissionEndpoint?.isEmpty == false,
                "permissionEndpoint should be non-empty for payload: \(payload.name)")
        #expect(config.resourceRegistrationEndpoint?.isEmpty == false,
                "resourceRegistrationEndpoint should be non-empty for payload: \(payload.name)")
        #expect(config.policyEndpoint?.isEmpty == false,
                "policyEndpoint should be non-empty for payload: \(payload.name)")
    }

    // MARK: - Negative Test

    @Test("Payload missing token_endpoint results in nil tokenEndpoint")
    func missingTokenEndpointDecodesToNil() throws {
        let json = """
        {
            "permission_endpoint": "https://keycloak.example.com/realms/test/authz/protection/permission",
            "resource_registration_endpoint": "https://keycloak.example.com/realms/test/authz/protection/resource_set",
            "policy_endpoint": "https://keycloak.example.com/realms/test/authz/protection/uma-policy"
        }
        """

        let data = Data(json.utf8)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let config = try decoder.decode(ServerConfiguration.self, from: data)

        #expect(config.tokenEndpoint == nil,
                "tokenEndpoint should be nil when token_endpoint is missing from JSON")
        // Other fields should still be decoded
        #expect(config.permissionEndpoint != nil)
        #expect(config.resourceRegistrationEndpoint != nil)
        #expect(config.policyEndpoint != nil)
    }
}
