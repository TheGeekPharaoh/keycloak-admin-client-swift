import Foundation

/// Represents a group in Keycloak. Maps to Java's `GroupRepresentation`.
public struct GroupRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var description: String?
    public var path: String?
    public var parentId: String?
    public var subGroupCount: Int64?
    public var subGroups: [GroupRepresentation]?
    public var attributes: [String: [String]]?
    public var realmRoles: [String]?
    public var clientRoles: [String: [String]]?
    public var access: [String: Bool]?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        path: String? = nil,
        parentId: String? = nil,
        subGroupCount: Int64? = nil,
        subGroups: [GroupRepresentation]? = nil,
        attributes: [String: [String]]? = nil,
        realmRoles: [String]? = nil,
        clientRoles: [String: [String]]? = nil,
        access: [String: Bool]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.path = path
        self.parentId = parentId
        self.subGroupCount = subGroupCount
        self.subGroups = subGroups
        self.attributes = attributes
        self.realmRoles = realmRoles
        self.clientRoles = clientRoles
        self.access = access
    }
}
