import Foundation

/// Represents a role in Keycloak. Maps to Java's `RoleRepresentation`.
public struct RoleRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var description: String?
    public var composite: Bool?
    public var clientRole: Bool?
    public var composites: Composites?
    public var containerId: String?
    public var attributes: [String: [String]]?

    /// Nested composite role mappings.
    public struct Composites: Codable, Sendable {
        public var realm: [String]?
        public var client: [String: [String]]?

        public init(
            realm: [String]? = nil,
            client: [String: [String]]? = nil
        ) {
            self.realm = realm
            self.client = client
        }
    }

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        composite: Bool? = nil,
        clientRole: Bool? = nil,
        composites: Composites? = nil,
        containerId: String? = nil,
        attributes: [String: [String]]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.composite = composite
        self.clientRole = clientRole
        self.composites = composites
        self.containerId = containerId
        self.attributes = attributes
    }
}
