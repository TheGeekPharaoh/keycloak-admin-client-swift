import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Equatable conformance for test assertions

extension AccessTokenResponse: Equatable {
    public static func == (lhs: AccessTokenResponse, rhs: AccessTokenResponse) -> Bool {
        lhs.accessToken == rhs.accessToken
            && lhs.expiresIn == rhs.expiresIn
            && lhs.refreshExpiresIn == rhs.refreshExpiresIn
            && lhs.refreshToken == rhs.refreshToken
            && lhs.tokenType == rhs.tokenType
            && lhs.idToken == rhs.idToken
            && lhs.notBeforePolicy == rhs.notBeforePolicy
            && lhs.sessionState == rhs.sessionState
            && lhs.scope == rhs.scope
            && lhs.error == rhs.error
            && lhs.errorDescription == rhs.errorDescription
            && lhs.errorUri == rhs.errorUri
    }
}

// MARK: - Property 9: DTO Round-Trip Serialization (AccessTokenResponse)

/// **Validates: Requirements 7.6**
///
/// Property 9: DTO Round-Trip Serialization —
/// Encoding an `AccessTokenResponse` instance to JSON and decoding the result
/// produces a value equivalent to the original. Specifically verifies that
/// `notBeforePolicy` round-trips through its explicit `CodingKey` ("not-before-policy").
@Suite("AccessTokenResponse Round-Trip (Property 9)")
struct AccessTokenResponseRoundTripTests {

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - Round-trip with all fields populated

    /// **Validates: Requirements 7.6**
    ///
    /// Encode an `AccessTokenResponse` with all fields populated to JSON,
    /// decode the result, and assert the decoded value equals the original.
    @Test("round-trips with all fields populated")
    func roundTripAllFieldsPopulated() throws {
        let original = AccessTokenResponse(
            accessToken: "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.test",
            expiresIn: 300,
            refreshExpiresIn: 1800,
            refreshToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.refresh",
            tokenType: "Bearer",
            idToken: "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9.idtoken",
            notBeforePolicy: 0,
            sessionState: "abc-123-def-456",
            scope: "openid profile email",
            error: nil,
            errorDescription: nil,
            errorUri: nil
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(AccessTokenResponse.self, from: data)

        #expect(decoded == original)
    }

    // MARK: - Round-trip with some fields nil

    /// **Validates: Requirements 7.6**
    ///
    /// Encode an `AccessTokenResponse` with some fields nil to JSON,
    /// decode the result, and assert the decoded value equals the original.
    @Test("round-trips with some fields nil")
    func roundTripSomeFieldsNil() throws {
        let original = AccessTokenResponse(
            accessToken: "token123",
            expiresIn: 60,
            refreshExpiresIn: nil,
            refreshToken: nil,
            tokenType: "Bearer",
            idToken: nil,
            notBeforePolicy: 42,
            sessionState: nil,
            scope: "openid",
            error: nil,
            errorDescription: nil,
            errorUri: nil
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(AccessTokenResponse.self, from: data)

        #expect(decoded == original)
    }

    // MARK: - Round-trip with error fields populated

    /// **Validates: Requirements 7.6**
    ///
    /// Encode an `AccessTokenResponse` representing an error response,
    /// decode the result, and assert the decoded value equals the original.
    @Test("round-trips with error fields populated")
    func roundTripErrorFields() throws {
        let original = AccessTokenResponse(
            accessToken: nil,
            expiresIn: nil,
            refreshExpiresIn: nil,
            refreshToken: nil,
            tokenType: nil,
            idToken: nil,
            notBeforePolicy: nil,
            sessionState: nil,
            scope: nil,
            error: "invalid_grant",
            errorDescription: "Invalid user credentials",
            errorUri: "https://keycloak.example.com/errors/invalid_grant"
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(AccessTokenResponse.self, from: data)

        #expect(decoded == original)
    }

    // MARK: - notBeforePolicy CodingKey verification

    /// **Validates: Requirements 7.6**
    ///
    /// Verify that `notBeforePolicy` encodes to the JSON key `"not-before-policy"`
    /// (not `"notBeforePolicy"` or `"not_before_policy"`) and round-trips correctly.
    @Test("notBeforePolicy encodes as 'not-before-policy' JSON key")
    func notBeforePolicyCodingKey() throws {
        let original = AccessTokenResponse(
            notBeforePolicy: 12345
        )

        let data = try encoder.encode(original)
        let jsonString = String(data: data, encoding: .utf8)!

        // Verify the JSON contains the correct hyphenated key
        #expect(jsonString.contains("\"not-before-policy\""))
        // Verify it does NOT contain camelCase or snake_case variants
        #expect(!jsonString.contains("\"notBeforePolicy\""))
        #expect(!jsonString.contains("\"not_before_policy\""))

        // Verify round-trip through the explicit CodingKey
        let decoded = try decoder.decode(AccessTokenResponse.self, from: data)
        #expect(decoded.notBeforePolicy == 12345)
        #expect(decoded == original)
    }

    // MARK: - Parameterized property test across multiple instances

    /// Sample `AccessTokenResponse` instances covering various field combinations
    /// to verify the round-trip property holds universally.
    static let sampleInstances: [AccessTokenResponse] = [
        // All fields populated
        AccessTokenResponse(
            accessToken: "access-1",
            expiresIn: 300,
            refreshExpiresIn: 1800,
            refreshToken: "refresh-1",
            tokenType: "Bearer",
            idToken: "id-1",
            notBeforePolicy: 0,
            sessionState: "session-1",
            scope: "openid profile",
            error: nil,
            errorDescription: nil,
            errorUri: nil
        ),
        // Minimal token response
        AccessTokenResponse(
            accessToken: "minimal-token",
            expiresIn: 60,
            tokenType: "Bearer"
        ),
        // All fields nil (empty response)
        AccessTokenResponse(),
        // Negative notBeforePolicy
        AccessTokenResponse(
            notBeforePolicy: -1
        ),
        // Large numeric values
        AccessTokenResponse(
            expiresIn: Int.max,
            refreshExpiresIn: Int.max,
            notBeforePolicy: Int.max
        ),
        // Special characters in string fields
        AccessTokenResponse(
            accessToken: "token/with+special=chars&more",
            sessionState: "state-with-émojis-🔐",
            scope: "scope:with spaces\tand\nnewlines"
        ),
    ]

    /// **Validates: Requirements 7.6**
    ///
    /// Property 9: For all `AccessTokenResponse` instances, encoding to JSON
    /// and decoding back produces an equivalent value.
    @Test("round-trip property holds for diverse instances", arguments: sampleInstances)
    func roundTripProperty(instance: AccessTokenResponse) throws {
        let data = try encoder.encode(instance)
        let decoded = try decoder.decode(AccessTokenResponse.self, from: data)

        #expect(decoded == instance)
    }
}
