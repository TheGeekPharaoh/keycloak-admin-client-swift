import Foundation

/// User-based policy representation.
/// Maps to Java's `UserPolicyRepresentation`.
public struct UserPolicyRepresentation: Codable, Sendable {
    // Base fields from PolicyRepresentation
    public var id: String?
    public var name: String?
    public var description: String?
    public var type: String?
    public var policies: [String]?
    public var resources: [String]?
    public var scopes: [String]?
    public var logic: Logic?
    public var decisionStrategy: DecisionStrategy?
    public var owner: String?
    public var config: [String: String]?

    // Subtype-specific field
    public var users: [String]?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        type: String? = nil,
        policies: [String]? = nil,
        resources: [String]? = nil,
        scopes: [String]? = nil,
        logic: Logic? = nil,
        decisionStrategy: DecisionStrategy? = nil,
        owner: String? = nil,
        config: [String: String]? = nil,
        users: [String]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.policies = policies
        self.resources = resources
        self.scopes = scopes
        self.logic = logic
        self.decisionStrategy = decisionStrategy
        self.owner = owner
        self.config = config
        self.users = users
    }
}
