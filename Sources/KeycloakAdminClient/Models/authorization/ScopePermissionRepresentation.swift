import Foundation

public struct ScopePermissionRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var description: String?
    public var type: String?
    public var logic: Logic?
    public var decisionStrategy: DecisionStrategy?
    public var resourceType: String?
    public var resources: [String]?
    public var scopes: [String]?
    public var policies: [String]?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        type: String? = nil,
        logic: Logic? = nil,
        decisionStrategy: DecisionStrategy? = nil,
        resourceType: String? = nil,
        resources: [String]? = nil,
        scopes: [String]? = nil,
        policies: [String]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.logic = logic
        self.decisionStrategy = decisionStrategy
        self.resourceType = resourceType
        self.resources = resources
        self.scopes = scopes
        self.policies = policies
    }
}
