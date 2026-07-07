import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Equatable conformances for authorization DTO test assertions

extension ResourceRepresentation: Equatable {
    public static func == (lhs: ResourceRepresentation, rhs: ResourceRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.displayName == rhs.displayName
            && lhs.uris == rhs.uris
            && lhs.type == rhs.type
            && lhs.iconUri == rhs.iconUri
            && lhs.ownerManagedAccess == rhs.ownerManagedAccess
            && lhs.owner == rhs.owner
            && lhs.scopes == rhs.scopes
            && lhs.attributes == rhs.attributes
    }
}

extension ResourceOwnerRepresentation: Equatable {
    public static func == (lhs: ResourceOwnerRepresentation, rhs: ResourceOwnerRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
    }
}

extension ScopeRepresentation: Equatable {
    public static func == (lhs: ScopeRepresentation, rhs: ScopeRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.iconUri == rhs.iconUri
            && lhs.displayName == rhs.displayName
    }
}

extension PolicyRepresentation: Equatable {
    public static func == (lhs: PolicyRepresentation, rhs: PolicyRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.type == rhs.type
            && lhs.policies == rhs.policies
            && lhs.resources == rhs.resources
            && lhs.scopes == rhs.scopes
            && lhs.logic == rhs.logic
            && lhs.decisionStrategy == rhs.decisionStrategy
            && lhs.owner == rhs.owner
            && lhs.config == rhs.config
    }
}

extension ResourcePermissionRepresentation: Equatable {
    public static func == (lhs: ResourcePermissionRepresentation, rhs: ResourcePermissionRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.type == rhs.type
            && lhs.policies == rhs.policies
            && lhs.resources == rhs.resources
            && lhs.scopes == rhs.scopes
            && lhs.logic == rhs.logic
            && lhs.decisionStrategy == rhs.decisionStrategy
            && lhs.resourceType == rhs.resourceType
    }
}

extension ScopePermissionRepresentation: Equatable {
    public static func == (lhs: ScopePermissionRepresentation, rhs: ScopePermissionRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.type == rhs.type
            && lhs.logic == rhs.logic
            && lhs.decisionStrategy == rhs.decisionStrategy
            && lhs.resourceType == rhs.resourceType
            && lhs.resources == rhs.resources
            && lhs.scopes == rhs.scopes
            && lhs.policies == rhs.policies
    }
}

// MARK: - Property 9: DTO Round-Trip Serialization (Authorization DTOs)

/// **Validates: Requirements 7.6**
///
/// Property 9: DTO Round-Trip Serialization —
/// Encoding authorization DTO instances to JSON with `JSONEncoder` and decoding with `JSONDecoder`
/// produces values equivalent to the originals. Covers `ResourceRepresentation` (verifying `_id`
/// CodingKey round-trips), `PolicyRepresentation`, `ResourceServerRepresentation`,
/// `ResourcePermissionRepresentation`, and `ScopePermissionRepresentation`.
/// Also verifies that `Logic`, `DecisionStrategy`, and `PolicyEnforcementMode` encode as uppercase strings.
@Suite("Authorization DTO Round-Trip (Property 9)")
struct AuthorizationDTORoundTripTests {

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - ResourceRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ResourceRepresentation round-trips with all fields populated")
    func resourceRepresentationFullRoundTrip() throws {
        let original = ResourceRepresentation(
            id: "res-abc-123",
            name: "My Resource",
            displayName: "My Display Resource",
            uris: ["/api/resource", "/api/resource/*"],
            type: "urn:my-app:resources:default",
            scopes: [
                ScopeRepresentation(id: "scope-1", name: "read", displayName: "Read Access")
            ],
            iconUri: "https://example.com/icon.png",
            owner: ResourceOwnerRepresentation(id: "owner-1", name: "admin"),
            ownerManagedAccess: true,
            attributes: ["category": ["important", "public"]]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourceRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ResourceRepresentation round-trips with minimal fields (empty instance)")
    func resourceRepresentationMinimalRoundTrip() throws {
        let original = ResourceRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourceRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.5, 7.6**
    @Test("ResourceRepresentation encodes id field as '_id' JSON key")
    func resourceRepresentationIdEncodesAsUnderscoreId() throws {
        let original = ResourceRepresentation(id: "test-resource-id")

        let data = try encoder.encode(original)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])

        // Verify the JSON output contains "_id" key (not "id")
        #expect(json["_id"] as? String == "test-resource-id")
        #expect(json["id"] == nil)

        // Verify round-trip
        let decoded = try decoder.decode(ResourceRepresentation.self, from: data)
        #expect(decoded.id == "test-resource-id")
    }

    // MARK: - PolicyRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("PolicyRepresentation round-trips with all fields populated")
    func policyRepresentationFullRoundTrip() throws {
        let original = PolicyRepresentation(
            id: "policy-xyz",
            name: "Admin Policy",
            description: "Policy for admin access",
            type: "role",
            policies: ["sub-policy-1", "sub-policy-2"],
            resources: ["resource-1"],
            scopes: ["read", "write"],
            logic: .positive,
            decisionStrategy: .unanimous,
            owner: "admin-user",
            config: ["roles": "[{\"id\":\"admin\"}]"]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(PolicyRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("PolicyRepresentation round-trips with minimal fields (empty instance)")
    func policyRepresentationMinimalRoundTrip() throws {
        let original = PolicyRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(PolicyRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - ResourceServerRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ResourceServerRepresentation round-trips with all fields populated")
    func resourceServerRepresentationFullRoundTrip() throws {
        let original = ResourceServerRepresentation(
            id: "rs-001",
            clientId: "my-client",
            name: "My Resource Server",
            allowRemoteResourceManagement: true,
            policyEnforcementMode: .enforcing,
            resources: [
                ResourceRepresentation(id: "res-1", name: "Resource 1", type: "default")
            ],
            policies: [
                PolicyRepresentation(id: "pol-1", name: "Default Policy", type: "role", logic: .positive)
            ],
            scopes: [
                ScopeRepresentation(id: "sc-1", name: "read")
            ],
            decisionStrategy: .affirmative
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourceServerRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ResourceServerRepresentation round-trips with minimal fields (empty instance)")
    func resourceServerRepresentationMinimalRoundTrip() throws {
        let original = ResourceServerRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourceServerRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - ResourcePermissionRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ResourcePermissionRepresentation round-trips with all fields populated")
    func resourcePermissionRepresentationFullRoundTrip() throws {
        let original = ResourcePermissionRepresentation(
            id: "perm-res-1",
            name: "Resource Permission",
            description: "Grants access to resource-1",
            type: "resource",
            policies: ["policy-1", "policy-2"],
            resources: ["resource-1"],
            scopes: ["read", "write"],
            logic: .positive,
            decisionStrategy: .affirmative,
            resourceType: "urn:my-app:resources:default"
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourcePermissionRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ResourcePermissionRepresentation round-trips with minimal fields (empty instance)")
    func resourcePermissionRepresentationMinimalRoundTrip() throws {
        let original = ResourcePermissionRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ResourcePermissionRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - ScopePermissionRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ScopePermissionRepresentation round-trips with all fields populated")
    func scopePermissionRepresentationFullRoundTrip() throws {
        let original = ScopePermissionRepresentation(
            id: "perm-scope-1",
            name: "Scope Permission",
            description: "Grants scope-based access",
            type: "scope",
            logic: .negative,
            decisionStrategy: .consensus,
            resourceType: "urn:my-app:resources:api",
            resources: ["resource-2"],
            scopes: ["delete"],
            policies: ["policy-3"]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ScopePermissionRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ScopePermissionRepresentation round-trips with minimal fields (empty instance)")
    func scopePermissionRepresentationMinimalRoundTrip() throws {
        let original = ScopePermissionRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ScopePermissionRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - Enum Raw Value Encoding Tests

    /// **Validates: Requirements 7.8**
    @Test("Logic enum encodes as uppercase string",
          arguments: [(Logic.positive, "POSITIVE"), (Logic.negative, "NEGATIVE")])
    func logicEncodesAsUppercase(value: Logic, expected: String) throws {
        let data = try encoder.encode(value)
        let jsonString = String(data: data, encoding: .utf8)
        #expect(jsonString == "\"\(expected)\"")
    }

    /// **Validates: Requirements 7.8**
    @Test("DecisionStrategy enum encodes as uppercase string",
          arguments: [
            (DecisionStrategy.affirmative, "AFFIRMATIVE"),
            (DecisionStrategy.unanimous, "UNANIMOUS"),
            (DecisionStrategy.consensus, "CONSENSUS")
          ])
    func decisionStrategyEncodesAsUppercase(value: DecisionStrategy, expected: String) throws {
        let data = try encoder.encode(value)
        let jsonString = String(data: data, encoding: .utf8)
        #expect(jsonString == "\"\(expected)\"")
    }

    /// **Validates: Requirements 7.8**
    @Test("PolicyEnforcementMode enum encodes as uppercase string",
          arguments: [
            (PolicyEnforcementMode.enforcing, "ENFORCING"),
            (PolicyEnforcementMode.permissive, "PERMISSIVE"),
            (PolicyEnforcementMode.disabled, "DISABLED")
          ])
    func policyEnforcementModeEncodesAsUppercase(value: PolicyEnforcementMode, expected: String) throws {
        let data = try encoder.encode(value)
        let jsonString = String(data: data, encoding: .utf8)
        #expect(jsonString == "\"\(expected)\"")
    }
}
