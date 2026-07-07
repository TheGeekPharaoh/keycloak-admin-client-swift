import Foundation

/// Logical evaluation strategy for policies.
public enum Logic: String, Codable, Sendable {
    case positive = "POSITIVE"
    case negative = "NEGATIVE"
}

/// Strategy for combining policy decisions.
public enum DecisionStrategy: String, Codable, Sendable {
    case affirmative = "AFFIRMATIVE"
    case unanimous = "UNANIMOUS"
    case consensus = "CONSENSUS"
}

/// Mode for enforcing authorization policies.
public enum PolicyEnforcementMode: String, Codable, Sendable {
    case enforcing = "ENFORCING"
    case permissive = "PERMISSIVE"
    case disabled = "DISABLED"
}

/// Represents an authorization resource server. Maps to Java's `ResourceServerRepresentation`.
public struct ResourceServerRepresentation: Codable, Sendable {
    public var id: String?
    public var clientId: String?
    public var name: String?
    public var allowRemoteResourceManagement: Bool?
    public var policyEnforcementMode: PolicyEnforcementMode?
    public var resources: [ResourceRepresentation]?
    public var policies: [PolicyRepresentation]?
    public var scopes: [ScopeRepresentation]?
    public var decisionStrategy: DecisionStrategy?

    public init(
        id: String? = nil,
        clientId: String? = nil,
        name: String? = nil,
        allowRemoteResourceManagement: Bool? = nil,
        policyEnforcementMode: PolicyEnforcementMode? = nil,
        resources: [ResourceRepresentation]? = nil,
        policies: [PolicyRepresentation]? = nil,
        scopes: [ScopeRepresentation]? = nil,
        decisionStrategy: DecisionStrategy? = nil
    ) {
        self.id = id
        self.clientId = clientId
        self.name = name
        self.allowRemoteResourceManagement = allowRemoteResourceManagement
        self.policyEnforcementMode = policyEnforcementMode
        self.resources = resources
        self.policies = policies
        self.scopes = scopes
        self.decisionStrategy = decisionStrategy
    }
}
