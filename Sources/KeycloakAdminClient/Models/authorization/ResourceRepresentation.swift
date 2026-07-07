import Foundation

public struct ResourceRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var displayName: String?
    public var uris: [String]?
    public var type: String?
    public var scopes: [ScopeRepresentation]?
    public var iconUri: String?
    public var owner: ResourceOwnerRepresentation?
    public var ownerManagedAccess: Bool?
    public var attributes: [String: [String]]?

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, displayName, uris, type, scopes
        case iconUri = "icon_uri"
        case owner, ownerManagedAccess, attributes
    }

    public init(
        id: String? = nil,
        name: String? = nil,
        displayName: String? = nil,
        uris: [String]? = nil,
        type: String? = nil,
        scopes: [ScopeRepresentation]? = nil,
        iconUri: String? = nil,
        owner: ResourceOwnerRepresentation? = nil,
        ownerManagedAccess: Bool? = nil,
        attributes: [String: [String]]? = nil
    ) {
        self.id = id
        self.name = name
        self.displayName = displayName
        self.uris = uris
        self.type = type
        self.scopes = scopes
        self.iconUri = iconUri
        self.owner = owner
        self.ownerManagedAccess = ownerManagedAccess
        self.attributes = attributes
    }
}

public struct ResourceOwnerRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?

    public init(
        id: String? = nil,
        name: String? = nil
    ) {
        self.id = id
        self.name = name
    }
}
