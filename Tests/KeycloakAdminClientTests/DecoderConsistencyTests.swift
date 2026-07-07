import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Property 6: Decoder Consistency

/// **Validates: Requirements 7.2**
///
/// Property 6: Decoder Consistency —
/// Verifies that representative snake_case and camelCase JSON payloads from
/// Keycloak decode correctly using the same plain `JSONDecoder()` that the
/// library uses internally. The library relies on explicit `CodingKeys` for
/// snake_case/hyphenated fields (e.g., `AccessTokenResponse`) and default
/// property-name matching for camelCase fields (e.g., `UserRepresentation`).
@Suite("Decoder Consistency (Property 6)")
struct DecoderConsistencyTests {

    /// The decoder used by the library: a plain JSONDecoder with no custom
    /// key decoding strategy. This mirrors what `KeycloakClient` and
    /// `TokenManager` use internally.
    private let decoder = JSONDecoder()

    // MARK: - Token Response (snake_case JSON with explicit CodingKeys)

    /// **Validates: Requirements 7.2**
    ///
    /// A real-world Keycloak token endpoint response uses snake_case keys like
    /// `access_token`, `expires_in`, `refresh_token`, etc. The library's
    /// `AccessTokenResponse` handles these via explicit CodingKeys.
    @Test("decodes snake_case token response JSON correctly")
    func decodesSnakeCaseTokenResponse() throws {
        let json = """
        {
            "access_token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.example",
            "expires_in": 300,
            "refresh_expires_in": 1800,
            "refresh_token": "eyJhbGciOiJIUzI1NiJ9.refresh",
            "token_type": "Bearer",
            "id_token": "eyJhbGciOiJSUzI1NiJ9.idtoken",
            "not-before-policy": 0,
            "session_state": "abc-123-session",
            "scope": "openid profile email"
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(AccessTokenResponse.self, from: json)

        #expect(response.accessToken == "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.example")
        #expect(response.expiresIn == 300)
        #expect(response.refreshExpiresIn == 1800)
        #expect(response.refreshToken == "eyJhbGciOiJIUzI1NiJ9.refresh")
        #expect(response.tokenType == "Bearer")
        #expect(response.idToken == "eyJhbGciOiJSUzI1NiJ9.idtoken")
        #expect(response.notBeforePolicy == 0)
        #expect(response.sessionState == "abc-123-session")
        #expect(response.scope == "openid profile email")
    }

    /// **Validates: Requirements 7.2**
    ///
    /// A minimal token response containing only `access_token` and `expires_in`
    /// should still decode successfully, with all other fields nil.
    @Test("decodes minimal token response with only access_token and expires_in")
    func decodesMinimalTokenResponse() throws {
        let json = """
        {
            "access_token": "x",
            "expires_in": 3600
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(AccessTokenResponse.self, from: json)

        #expect(response.accessToken == "x")
        #expect(response.expiresIn == 3600)
        #expect(response.refreshToken == nil)
        #expect(response.refreshExpiresIn == nil)
        #expect(response.tokenType == nil)
        #expect(response.notBeforePolicy == nil)
        #expect(response.sessionState == nil)
        #expect(response.scope == nil)
    }

    /// **Validates: Requirements 7.2**
    ///
    /// An error response from the token endpoint uses snake_case keys like
    /// `error_description`. Verify the decoder handles this correctly.
    @Test("decodes token error response with error_description")
    func decodesTokenErrorResponse() throws {
        let json = """
        {
            "error": "invalid_grant",
            "error_description": "Invalid user credentials",
            "error_uri": "https://keycloak.example.com/errors"
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(AccessTokenResponse.self, from: json)

        #expect(response.error == "invalid_grant")
        #expect(response.errorDescription == "Invalid user credentials")
        #expect(response.errorUri == "https://keycloak.example.com/errors")
        #expect(response.accessToken == nil)
    }

    // MARK: - User Representation (camelCase JSON, no CodingKeys)

    /// **Validates: Requirements 7.2**
    ///
    /// Keycloak's user endpoint returns camelCase JSON keys like `firstName`,
    /// `lastName`, `emailVerified`. The library's `UserRepresentation` uses
    /// Swift's default property-name matching (no CodingKeys needed).
    @Test("decodes camelCase user representation JSON correctly")
    func decodesCamelCaseUserRepresentation() throws {
        let json = """
        {
            "id": "user-uuid-1234",
            "username": "testuser",
            "firstName": "John",
            "lastName": "Doe",
            "email": "john.doe@example.com",
            "emailVerified": true,
            "enabled": true,
            "createdTimestamp": 1700000000000,
            "notBefore": 0
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(UserRepresentation.self, from: json)

        #expect(user.id == "user-uuid-1234")
        #expect(user.username == "testuser")
        #expect(user.firstName == "John")
        #expect(user.lastName == "Doe")
        #expect(user.email == "john.doe@example.com")
        #expect(user.emailVerified == true)
        #expect(user.enabled == true)
        #expect(user.createdTimestamp == 1700000000000)
        #expect(user.notBefore == 0)
    }

    /// **Validates: Requirements 7.2**
    ///
    /// A user representation with attributes and nested arrays should decode
    /// correctly using the library's plain decoder.
    @Test("decodes user with attributes and nested collections")
    func decodesUserWithAttributes() throws {
        let json = """
        {
            "id": "user-456",
            "username": "admin",
            "attributes": {
                "department": ["engineering"],
                "locale": ["en", "fr"]
            },
            "realmRoles": ["admin", "user"],
            "requiredActions": ["UPDATE_PASSWORD"]
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(UserRepresentation.self, from: json)

        #expect(user.id == "user-456")
        #expect(user.username == "admin")
        #expect(user.attributes?["department"] == ["engineering"])
        #expect(user.attributes?["locale"] == ["en", "fr"])
        #expect(user.realmRoles == ["admin", "user"])
        #expect(user.requiredActions == ["UPDATE_PASSWORD"])
    }

    // MARK: - Group Representation (camelCase JSON)

    /// **Validates: Requirements 7.2**
    ///
    /// Groups use camelCase keys like `subGroupCount`, `parentId`.
    @Test("decodes camelCase group representation JSON correctly")
    func decodesCamelCaseGroupRepresentation() throws {
        let json = """
        {
            "id": "group-1",
            "name": "Admins",
            "path": "/Admins",
            "parentId": "root-group",
            "subGroupCount": 3,
            "subGroups": []
        }
        """.data(using: .utf8)!

        let group = try decoder.decode(GroupRepresentation.self, from: json)

        #expect(group.id == "group-1")
        #expect(group.name == "Admins")
        #expect(group.path == "/Admins")
        #expect(group.parentId == "root-group")
        #expect(group.subGroupCount == 3)
        #expect(group.subGroups?.isEmpty == true)
    }

    // MARK: - Real-world Keycloak Payloads

    /// **Validates: Requirements 7.2**
    ///
    /// A complete real-world token response from a Keycloak server, including
    /// all standard fields. Verifies the library's decoder handles the full
    /// payload structure as returned by a live Keycloak instance.
    @Test("decodes a complete real-world Keycloak token response")
    func decodesRealWorldTokenPayload() throws {
        let json = """
        {
            "access_token": "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwiata",
            "expires_in": 300,
            "refresh_expires_in": 1800,
            "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCIgOiAiSldUIiwia2lk",
            "token_type": "Bearer",
            "id_token": "eyJhbGciOiJSUzI1NiIsInR5cCIgOiAiSldUIiwia2lk",
            "not-before-policy": 1609459200,
            "session_state": "8f3c2e1a-b4d5-4f6e-9a7b-c8d9e0f1a2b3",
            "scope": "openid email profile offline_access"
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(AccessTokenResponse.self, from: json)

        // All snake_case fields should decode via CodingKeys
        #expect(response.accessToken != nil)
        #expect(response.expiresIn == 300)
        #expect(response.refreshExpiresIn == 1800)
        #expect(response.refreshToken != nil)
        #expect(response.tokenType == "Bearer")
        #expect(response.idToken != nil)
        // Hyphenated key decodes via explicit CodingKey
        #expect(response.notBeforePolicy == 1609459200)
        #expect(response.sessionState == "8f3c2e1a-b4d5-4f6e-9a7b-c8d9e0f1a2b3")
        #expect(response.scope == "openid email profile offline_access")
    }

    /// **Validates: Requirements 7.2**
    ///
    /// A real-world Keycloak user response that exercises many optional fields.
    /// Verifies the decoder handles complex nested structures correctly.
    @Test("decodes a real-world Keycloak user response")
    func decodesRealWorldUserPayload() throws {
        let json = """
        {
            "id": "f7b3c2a1-d4e5-6789-abcd-ef0123456789",
            "createdTimestamp": 1700000000000,
            "username": "john.doe",
            "enabled": true,
            "emailVerified": true,
            "firstName": "John",
            "lastName": "Doe",
            "email": "john.doe@company.com",
            "attributes": {
                "locale": ["en"],
                "phone": ["+1-555-0100"]
            },
            "disableableCredentialTypes": [],
            "requiredActions": [],
            "notBefore": 0,
            "access": {
                "manageGroupMembership": true,
                "view": true,
                "mapRoles": true,
                "impersonate": true,
                "manage": true
            }
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(UserRepresentation.self, from: json)

        #expect(user.id == "f7b3c2a1-d4e5-6789-abcd-ef0123456789")
        #expect(user.createdTimestamp == 1700000000000)
        #expect(user.username == "john.doe")
        #expect(user.enabled == true)
        #expect(user.emailVerified == true)
        #expect(user.firstName == "John")
        #expect(user.lastName == "Doe")
        #expect(user.email == "john.doe@company.com")
        #expect(user.attributes?["locale"] == ["en"])
        #expect(user.attributes?["phone"] == ["+1-555-0100"])
        #expect(user.disableableCredentialTypes == [])
        #expect(user.requiredActions == [])
        #expect(user.notBefore == 0)
        #expect(user.access?["manage"] == true)
        #expect(user.access?["view"] == true)
    }

    // MARK: - Parameterized: Multiple snake_case JSON payloads decode consistently

    /// Representative JSON payloads from different Keycloak endpoints.
    /// Each tuple contains a JSON string and a description for diagnostics.
    static let representativePayloads: [(json: String, description: String)] = [
        (
            """
            {"access_token":"tok1","expires_in":60,"token_type":"Bearer"}
            """,
            "minimal token response"
        ),
        (
            """
            {"access_token":"tok2","expires_in":300,"refresh_expires_in":1800,"refresh_token":"ref","token_type":"Bearer","not-before-policy":0,"session_state":"sess","scope":"openid"}
            """,
            "full token response with not-before-policy"
        ),
        (
            """
            {"access_token":"tok3","expires_in":3600,"refresh_expires_in":0,"token_type":"Bearer","not-before-policy":-1}
            """,
            "token response with zero refresh and negative not-before-policy"
        ),
        (
            """
            {"error":"invalid_client","error_description":"Client authentication failed"}
            """,
            "token error response"
        ),
    ]

    /// **Validates: Requirements 7.2**
    ///
    /// Property 6: For every representative snake_case JSON payload, the
    /// library's plain decoder must decode without errors, confirming that
    /// the explicit CodingKeys correctly handle all key mappings.
    @Test("all representative snake_case payloads decode without errors",
          arguments: representativePayloads)
    func representativePayloadsDecodeConsistently(
        json: String, description: String
    ) throws {
        let data = json.data(using: .utf8)!
        let response = try decoder.decode(AccessTokenResponse.self, from: data)
        // The decode succeeded — verify at minimum that the type was produced
        #expect(response.accessToken != nil || response.error != nil,
                "Decoded \(description) should have either accessToken or error set")
    }

    // MARK: - Decoder does NOT use convertFromSnakeCase

    /// **Validates: Requirements 7.2**
    ///
    /// Verifies the library's design choice: the decoder is a plain JSONDecoder
    /// (no `.convertFromSnakeCase` strategy). This is correct because the library
    /// uses explicit CodingKeys for snake_case fields and some DTOs (like
    /// UserRepresentation) receive camelCase keys from Keycloak.
    ///
    /// If `.convertFromSnakeCase` were enabled, decoding a camelCase key like
    /// `"firstName"` would fail because the strategy expects `"first_name"`.
    @Test("plain decoder handles both snake_case (via CodingKeys) and camelCase (via property names)")
    func plainDecoderHandlesBothConventions() throws {
        // snake_case JSON decoded via explicit CodingKeys
        let tokenJSON = """
        {"access_token":"abc","expires_in":60}
        """.data(using: .utf8)!
        let token = try decoder.decode(AccessTokenResponse.self, from: tokenJSON)
        #expect(token.accessToken == "abc")
        #expect(token.expiresIn == 60)

        // camelCase JSON decoded via default property-name matching
        let userJSON = """
        {"firstName":"Jane","lastName":"Smith","emailVerified":false}
        """.data(using: .utf8)!
        let user = try decoder.decode(UserRepresentation.self, from: userJSON)
        #expect(user.firstName == "Jane")
        #expect(user.lastName == "Smith")
        #expect(user.emailVerified == false)
    }

    // MARK: - KeycloakErrorPayload decoder consistency

    /// **Validates: Requirements 7.2**
    ///
    /// The `KeycloakErrorPayload` must decode from server error responses.
    /// Since the library uses a plain decoder (no `.convertFromSnakeCase`),
    /// the JSON key must match the Swift property name exactly.
    @Test("decodes KeycloakErrorPayload from Keycloak error JSON")
    func decodesErrorPayloadFromKeycloakJSON() throws {
        let json = """
        {
            "error": "unknown_error",
            "errorMessage": "User not found",
            "errorDescription": "The requested user does not exist"
        }
        """.data(using: .utf8)!

        let payload = try decoder.decode(KeycloakErrorPayload.self, from: json)

        #expect(payload.error == "unknown_error")
        #expect(payload.errorMessage == "User not found")
        #expect(payload.errorDescription == "The requested user does not exist")
    }
}
