import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Property 10: URL Segment Encoding

/// **Validates: Requirements 5.1, 5.2**
///
/// Property 10: URL Segment Encoding —
/// For arbitrary path segment strings (including spaces, `/`, `?`, non-ASCII),
/// assert `buildRequest` produces a valid URL that, when parsed, recovers the
/// original segment.
@Suite("URL Segment Encoding Property")
struct URLSegmentEncodingPropertyTests {

    /// A collection of problematic path segments covering the full range of
    /// characters that require encoding: spaces, slashes, question marks,
    /// hash symbols, unicode characters, percent signs, and mixed combinations.
    static let pathSegments: [String] = [
        // Spaces
        "my realm",
        "realm with  multiple   spaces",
        // Slashes
        "realm/with/slashes",
        "a/b",
        // Question marks
        "realm?query",
        "what?is?this",
        // Hash symbols
        "realm#fragment",
        "#leading-hash",
        // Unicode / non-ASCII
        "réalm-ñoño",
        "领域",
        "مملكة",
        "日本語テスト",
        "emoji-🔑-realm",
        // Percent signs (tricky — must not double-encode)
        "100%realm",
        "already%20encoded",
        // Mixed problematic characters
        "my realm/sub?key#val",
        "user@domain.com",
        "name+value",
        "special&chars=here",
        // Edge cases
        "",            // empty string
        " ",           // single space
        "normal-id",   // already-valid segment
        "123e4567-e89b-12d3-a456-426614174000", // UUID (should pass through unchanged)
    ]

    /// **Validates: Requirements 5.1, 5.2**
    ///
    /// For each path segment, verify that:
    /// 1. `encodePathSegment` produces a string that, when used in a URL, creates a valid URL
    /// 2. The encoded segment does not contain raw `/`, `?`, or `#` (unless it was empty)
    /// 3. Percent-decoding the encoded segment recovers the original input
    @Test("encoded path segment produces valid URL and is recoverable",
          arguments: pathSegments)
    func encodedSegmentIsRecoverable(segment: String) async throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "master",
            clientId: "admin-cli",
            clientSecret: "secret",
            grantType: .clientCredentials
        )
        let client = KeycloakClient(configuration: config)

        // Step 1: Encode the segment using the client's encodePathSegment helper
        let encoded = await client.encodePathSegment(segment)

        // Step 2: Build a URL path using the encoded segment
        let basePath = "https://keycloak.example.com/admin/realms"
        let fullPath = "\(basePath)/\(encoded)"

        // Step 3: Build a request using buildRequest to verify it produces a valid URL
        let request = try await client.buildRequest(
            method: .GET,
            path: fullPath
        )

        // Step 4: Verify the URL is parseable
        let urlString = request.url
        let parsedURL = URL(string: urlString)
        #expect(parsedURL != nil, "URL must be parseable: \(urlString)")

        // Step 5: If the segment is non-empty, verify the encoded segment does not
        // contain raw problematic characters (/, ?, #) that would break URL structure
        if !segment.isEmpty {
            #expect(!encoded.contains("/"),
                    "Encoded segment must not contain raw '/': got \(encoded)")
            #expect(!encoded.contains("?"),
                    "Encoded segment must not contain raw '?': got \(encoded)")
            #expect(!encoded.contains("#"),
                    "Encoded segment must not contain raw '#': got \(encoded)")
        }

        // Step 6: Verify round-trip — percent-decoding the encoded segment
        // recovers the original input
        let recovered = encoded.removingPercentEncoding
        #expect(recovered == segment,
                "Percent-decoding must recover original segment. Original: '\(segment)', Encoded: '\(encoded)', Recovered: '\(recovered ?? "nil")'")

        // Cleanup
        try await client.shutdown()
    }
}
