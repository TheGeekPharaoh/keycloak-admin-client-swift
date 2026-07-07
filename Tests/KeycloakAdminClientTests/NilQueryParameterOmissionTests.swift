import Foundation
import Testing
import AsyncHTTPClient
import NIOHTTP1
@testable import KeycloakAdminClient

// MARK: - Property 11: Nil Query Parameter Omission

/// **Validates: Requirements 5.4**
///
/// Property 11: Nil Query Parameter Omission —
/// For any set of query parameters where some values are `nil`, the constructed
/// URL contains only the parameters whose values are non-nil.
@Suite("Property 11: Nil Query Parameter Omission")
struct NilQueryParameterOmissionTests {

    /// Represents a test case with a mix of nil and non-nil query parameter values.
    struct QueryParamTestCase: Sendable, CustomTestStringConvertible {
        let params: [(String, String?)]
        let testDescription: String
    }

    /// A variety of query parameter combinations exercising nil omission.
    static let queryParamCases: [QueryParamTestCase] = [
        // All nil values — URL should have no query string
        QueryParamTestCase(
            params: [("first", nil), ("max", nil), ("search", nil)],
            testDescription: "all params nil"
        ),
        // All non-nil values — URL should contain all params
        QueryParamTestCase(
            params: [("first", "0"), ("max", "10"), ("search", "admin")],
            testDescription: "all params non-nil"
        ),
        // Mixed nil and non-nil — only non-nil should appear
        QueryParamTestCase(
            params: [("first", "0"), ("max", nil), ("search", "admin")],
            testDescription: "mixed - middle param nil"
        ),
        QueryParamTestCase(
            params: [("first", nil), ("max", "10"), ("search", nil)],
            testDescription: "mixed - first and last nil"
        ),
        QueryParamTestCase(
            params: [("enabled", "true"), ("email", nil), ("username", "john"), ("exact", nil)],
            testDescription: "mixed - alternating nil/non-nil"
        ),
        // Single param nil
        QueryParamTestCase(
            params: [("q", nil)],
            testDescription: "single param nil"
        ),
        // Single param non-nil
        QueryParamTestCase(
            params: [("q", "realm:master")],
            testDescription: "single param non-nil"
        ),
        // Empty params array
        QueryParamTestCase(
            params: [],
            testDescription: "empty params array"
        ),
        // Params with empty string values (non-nil but empty — should be included)
        QueryParamTestCase(
            params: [("search", ""), ("first", nil), ("max", "20")],
            testDescription: "empty string value is non-nil and included"
        ),
        // Many params with varied nil patterns
        QueryParamTestCase(
            params: [
                ("briefRepresentation", "true"),
                ("first", nil),
                ("max", nil),
                ("search", "test"),
                ("exact", nil),
                ("enabled", "true"),
                ("emailVerified", nil)
            ],
            testDescription: "many params with scattered nils"
        ),
        // Params with spaces in values (percent-encoded but still non-nil)
        QueryParamTestCase(
            params: [("q", "name:hello world"), ("filter", nil), ("tag", "important")],
            testDescription: "spaces in non-nil values"
        ),
    ]

    /// **Validates: Requirements 5.4**
    ///
    /// For any set of query params with some nil values, assert the built URL
    /// contains only non-nil params and does not contain any nil param keys.
    @Test("nil query parameters are omitted from built URL",
          arguments: queryParamCases)
    func nilParamsOmittedFromURL(testCase: QueryParamTestCase) async throws {
        let config = try KeycloakConfiguration(
            serverURL: "https://keycloak.example.com",
            realm: "test-realm",
            clientId: "test-client",
            clientSecret: "secret",
            grantType: .clientCredentials
        )
        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)
        let client = KeycloakClient(configuration: config, httpClient: httpClient)
        defer { Task { try? await httpClient.shutdown() } }

        let request = try await client.buildRequest(
            method: .GET,
            path: "https://keycloak.example.com/admin/realms/test-realm/users",
            queryParams: testCase.params
        )

        let url = request.url

        // Identify which params are nil and which are non-nil
        let nilKeys = testCase.params.filter { $0.1 == nil }.map { $0.0 }
        let nonNilParams = testCase.params.filter { $0.1 != nil }

        // Parse the URL to inspect query components
        guard let urlComponents = URLComponents(string: url) else {
            Issue.record("Failed to parse URL: \(url)")
            return
        }

        let queryItems = urlComponents.queryItems ?? []

        // Property assertion 1: No nil-valued param key should appear in the URL query
        for nilKey in nilKeys {
            let found = queryItems.contains { $0.name == nilKey }
            #expect(!found, "Nil param '\(nilKey)' should NOT appear in URL but was found in: \(url)")
        }

        // Property assertion 2: All non-nil params should appear in the URL query
        for (key, _) in nonNilParams {
            let found = queryItems.contains { $0.name == key }
            #expect(found, "Non-nil param '\(key)' should appear in URL but was not found in: \(url)")
        }

        // Property assertion 3: The number of query items should equal the number of non-nil params
        #expect(queryItems.count == nonNilParams.count,
                "Expected \(nonNilParams.count) query items but found \(queryItems.count) in: \(url)")
    }
}
