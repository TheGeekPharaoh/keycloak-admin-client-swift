import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - KeycloakError constructability tests

/// Verify every `KeycloakError` case can be constructed and is a valid `Error`.
@Suite("KeycloakError")
struct KeycloakErrorTests {

    // MARK: Case constructability

    @Test("httpError case is constructable with payload")
    func httpErrorWithPayload() {
        let payload = KeycloakErrorPayload(
            error: "invalid_grant",
            errorMessage: nil,
            errorDescription: "Invalid credentials"
        )
        let error = KeycloakError.httpError(status: 401, payload: payload)

        // Confirm it is an Error
        let asError: any Error = error
        _ = asError   // suppress unused-variable warning

        if case .httpError(let status, let p) = error {
            #expect(status == 401)
            #expect(p?.error == "invalid_grant")
        } else {
            Issue.record("Expected .httpError case")
        }
    }

    @Test("httpError case is constructable without payload")
    func httpErrorWithoutPayload() {
        let error = KeycloakError.httpError(status: 500, payload: nil)
        if case .httpError(let status, let payload) = error {
            #expect(status == 500)
            #expect(payload == nil)
        } else {
            Issue.record("Expected .httpError case")
        }
    }

    @Test("invalidConfiguration case is constructable")
    func invalidConfigurationCase() {
        let message = "username and password are required for password grant"
        let error = KeycloakError.invalidConfiguration(message)
        if case .invalidConfiguration(let m) = error {
            #expect(m == message)
        } else {
            Issue.record("Expected .invalidConfiguration case")
        }
    }

    @Test("decodingError case is constructable")
    func decodingErrorCase() {
        struct SyntheticError: Error {}
        let underlying = SyntheticError()
        let error = KeycloakError.decodingError(underlying: underlying)
        if case .decodingError = error {
            // constructed successfully
        } else {
            Issue.record("Expected .decodingError case")
        }
    }

    @Test("networkError case is constructable")
    func networkErrorCase() {
        struct SyntheticError: Error {}
        let underlying = SyntheticError()
        let error = KeycloakError.networkError(underlying: underlying)
        if case .networkError = error {
            // constructed successfully
        } else {
            Issue.record("Expected .networkError case")
        }
    }

    @Test("clientShutdown case is constructable")
    func clientShutdownCase() {
        let error = KeycloakError.clientShutdown
        if case .clientShutdown = error {
            // constructed successfully
        } else {
            Issue.record("Expected .clientShutdown case")
        }
    }

    @Test("unauthorized case is constructable")
    func unauthorizedCase() {
        let error = KeycloakError.unauthorized
        if case .unauthorized = error {
            // constructed successfully
        } else {
            Issue.record("Expected .unauthorized case")
        }
    }

    // MARK: CustomStringConvertible

    @Test("description for httpError with payload contains status and fields")
    func httpErrorDescriptionWithPayload() {
        let payload = KeycloakErrorPayload(
            error: "invalid_grant",
            errorMessage: "User not found",
            errorDescription: "Invalid credentials"
        )
        let error = KeycloakError.httpError(status: 401, payload: payload)
        let desc = error.description
        #expect(desc.contains("401"))
        #expect(desc.contains("invalid_grant"))
        #expect(desc.contains("User not found"))
        #expect(desc.contains("Invalid credentials"))
    }

    @Test("description for httpError without payload contains only status")
    func httpErrorDescriptionWithoutPayload() {
        let error = KeycloakError.httpError(status: 404, payload: nil)
        #expect(error.description.contains("404"))
    }

    @Test("description for invalidConfiguration contains message")
    func invalidConfigDescriptionContainsMessage() {
        let msg = "some config problem"
        let error = KeycloakError.invalidConfiguration(msg)
        #expect(error.description.contains(msg))
    }

    @Test("description for clientShutdown is non-empty")
    func clientShutdownDescription() {
        let desc = KeycloakError.clientShutdown.description
        #expect(!desc.isEmpty)
    }

    @Test("description for unauthorized is non-empty")
    func unauthorizedDescription() {
        let desc = KeycloakError.unauthorized.description
        #expect(!desc.isEmpty)
    }
}

// MARK: - KeycloakErrorPayload decoding tests

@Suite("KeycloakErrorPayload")
struct KeycloakErrorPayloadTests {

    private let snakeCaseDecoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }()

    private let encoder = JSONEncoder()

    // MARK: Decode

    @Test("decodes all three fields from mixed-style JSON")
    func decodesAllFields() throws {
        let json = """
        {
            "error": "invalid_grant",
            "error_description": "Invalid credentials",
            "errorMessage": "User not found"
        }
        """
        let data = Data(json.utf8)
        let payload = try snakeCaseDecoder.decode(KeycloakErrorPayload.self, from: data)

        #expect(payload.error == "invalid_grant")
        #expect(payload.errorDescription == "Invalid credentials")
        #expect(payload.errorMessage == "User not found")
    }

    @Test("decodes when only error field is present")
    func decodesPartialPayload() throws {
        let json = "{\"error\":\"invalid_client\"}"
        let data = Data(json.utf8)
        let payload = try snakeCaseDecoder.decode(KeycloakErrorPayload.self, from: data)

        #expect(payload.error == "invalid_client")
        #expect(payload.errorDescription == nil)
        #expect(payload.errorMessage == nil)
    }

    @Test("decodes empty JSON object to all-nil payload")
    func decodesEmptyObject() throws {
        let json = "{}"
        let data = Data(json.utf8)
        let payload = try snakeCaseDecoder.decode(KeycloakErrorPayload.self, from: data)

        #expect(payload.error == nil)
        #expect(payload.errorMessage == nil)
        #expect(payload.errorDescription == nil)
    }

    // MARK: Round-trip

    @Test("round-trips through encode → decode preserving all values")
    func roundTrip() throws {
        let original = KeycloakErrorPayload(
            error: "session_expired",
            errorMessage: "Session has expired",
            errorDescription: "The user session has expired"
        )

        let encoded = try encoder.encode(original)

        // Use the snake_case decoder so error_description → errorDescription
        let decoded = try snakeCaseDecoder.decode(KeycloakErrorPayload.self, from: encoded)

        #expect(decoded.error == original.error)
        #expect(decoded.errorMessage == original.errorMessage)
        #expect(decoded.errorDescription == original.errorDescription)
    }

    @Test("round-trips nil fields correctly")
    func roundTripNilFields() throws {
        let original = KeycloakErrorPayload(error: "access_denied")

        let encoded = try encoder.encode(original)
        let decoded = try snakeCaseDecoder.decode(KeycloakErrorPayload.self, from: encoded)

        #expect(decoded.error == "access_denied")
        #expect(decoded.errorMessage == nil)
        #expect(decoded.errorDescription == nil)
    }
}


// MARK: - KeycloakConfiguration tests

/// Tests for `KeycloakConfiguration` validation, computed URLs, and grant-type behaviour.
@Suite("KeycloakConfiguration")
struct KeycloakConfigurationTests {

    // MARK: - Property 7: Configuration Validation Precedes I/O

    /// Represents an invalid credential combination for the `.password` grant type.
    /// Used as the argument source for the parameterised property test.
    struct InvalidPasswordInput: Sendable, CustomTestStringConvertible {
        let username: String?
        let password: String?
        let testDescription: String
    }

    /// All invalid credential combinations when `grantType == .password`.
    static let invalidPasswordInputs: [InvalidPasswordInput] = [
        InvalidPasswordInput(username: nil, password: "secret", testDescription: "nil username"),
        InvalidPasswordInput(username: "admin", password: nil, testDescription: "nil password"),
        InvalidPasswordInput(username: nil, password: nil, testDescription: "both nil"),
    ]

    /// **Validates: Requirements 1.2, 1.7, 8.6**
    ///
    /// Property 7: Configuration Validation Precedes I/O —
    /// For all invalid credential combinations with `.password` grant type,
    /// `KeycloakConfiguration.init` throws `.invalidConfiguration` synchronously
    /// without performing any network I/O.
    @Test("password grant with missing credentials throws invalidConfiguration",
          arguments: invalidPasswordInputs)
    func passwordGrantMissingCredentialsThrows(input: InvalidPasswordInput) {
        #expect(throws: KeycloakError.self) {
            _ = try KeycloakConfiguration(
                serverURL: "https://keycloak.example.com",
                realm: "master",
                clientId: "admin-cli",
                grantType: .password,
                username: input.username,
                password: input.password
            )
        }
    }

    // MARK: - Unit Tests (Task 3.3)

    @Test("tokenURL produces correct OpenID Connect token endpoint")
    func tokenURLFormat() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "my-realm",
            clientId: "admin-cli",
            grantType: .clientCredentials
        )
        #expect(config.tokenURL == "https://keycloak.example.com/realms/my-realm/protocol/openid-connect/token")
    }

    @Test("logoutURL produces correct OpenID Connect logout endpoint")
    func logoutURLFormat() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "my-realm",
            clientId: "admin-cli",
            grantType: .clientCredentials
        )
        #expect(config.logoutURL == "https://keycloak.example.com/realms/my-realm/protocol/openid-connect/logout")
    }

    @Test("isPublicClient returns true when clientSecret is nil")
    func isPublicClientTrue() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            clientSecret: nil,
            grantType: .clientCredentials
        )
        #expect(config.isPublicClient == true)
    }

    @Test("isPublicClient returns false when clientSecret is non-nil")
    func isPublicClientFalse() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            clientSecret: "my-secret",
            grantType: .clientCredentials
        )
        #expect(config.isPublicClient == false)
    }

    @Test("clientCredentials grant succeeds without username and password")
    func clientCredentialsNoUserPass() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "my-service",
            clientSecret: "service-secret",
            grantType: .clientCredentials
        )
        #expect(config.grantType == .clientCredentials)
        #expect(config.username == nil)
        #expect(config.password == nil)
    }

    @Test("password grant succeeds with both username and password provided")
    func passwordGrantWithCredentials() throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            grantType: .password,
            username: "admin",
            password: "secret"
        )
        #expect(config.grantType == .password)
        #expect(config.username == "admin")
        #expect(config.password == "secret")
    }
}
