import Foundation

/// Authorization policy representation.
/// Maps to Java's `PolicyRepresentation`.
public struct PolicyRepresentation: Codable, Sendable {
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
    public var resourcesData: [ResourceRepresentation]?
    public var scopesData: [ScopeRepresentation]?
    public var config: [String: String]?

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
        resourcesData: [ResourceRepresentation]? = nil,
        scopesData: [ScopeRepresentation]? = nil,
        config: [String: String]? = nil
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
        self.resourcesData = resourcesData
        self.scopesData = scopesData
        self.config = config
    }
}
