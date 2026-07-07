import Foundation

/// Represents a realm component (e.g., user storage provider). Maps to Java's `ComponentRepresentation`.
public struct ComponentRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var providerId: String?
    public var providerType: String?
    public var parentId: String?
    public var subType: String?
    public var config: [String: [String]]?

    public init(
        id: String? = nil,
        name: String? = nil,
        providerId: String? = nil,
        providerType: String? = nil,
        parentId: String? = nil,
        subType: String? = nil,
        config: [String: [String]]? = nil
    ) {
        self.id = id
        self.name = name
        self.providerId = providerId
        self.providerType = providerType
        self.parentId = parentId
        self.subType = subType
        self.config = config
    }
}
