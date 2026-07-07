import Foundation

/// OAuth 2.0 scope representation for Keycloak Authorization Services.
/// Maps to Java's `ScopeRepresentation`.
public struct ScopeRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var iconUri: String?
    public var policies: [PolicyRepresentation]?
    public var resources: [ResourceRepresentation]?
    public var displayName: String?

    public init(
        id: String? = nil,
        name: String? = nil,
        iconUri: String? = nil,
        policies: [PolicyRepresentation]? = nil,
        resources: [ResourceRepresentation]? = nil,
        displayName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.iconUri = iconUri
        self.policies = policies
        self.resources = resources
        self.displayName = displayName
    }
}
