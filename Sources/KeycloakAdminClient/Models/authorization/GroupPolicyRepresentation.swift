import Foundation

/// Group definition used within a group-based policy.
public struct GroupDefinition: Codable, Sendable {
    public var id: String?
    public var path: String?
    public var extendChildren: Bool?

    public init(
        id: String? = nil,
        path: String? = nil,
        extendChildren: Bool? = nil
    ) {
        self.id = id
        self.path = path
        self.extendChildren = extendChildren
    }
}

/// Group-based policy representation.
/// Maps to Java's `GroupPolicyRepresentation`.
public struct GroupPolicyRepresentation: Codable, Sendable {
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

    // Subtype-specific fields
    public var groups: [GroupDefinition]?
    public var groupsClaim: String?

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
        groups: [GroupDefinition]? = nil,
        groupsClaim: String? = nil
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
        self.groups = groups
        self.groupsClaim = groupsClaim
    }
}
