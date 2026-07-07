/// A request to create a UMA permission ticket for a specific resource and optional scopes.
public struct PermissionRequest: Codable, Sendable {
    /// The ID of the resource to request permission for, mapped from the JSON key `resource_id`.
    public let resourceId: String

    /// Optional scopes to request permission for.
    public let scopes: [String]?

    enum CodingKeys: String, CodingKey {
        case resourceId = "resource_id"
        case scopes
    }

    public init(resourceId: String, scopes: [String]? = nil) {
        self.resourceId = resourceId
        self.scopes = scopes
    }
}

/// Response from a permission ticket creation request.
public struct PermissionResponse: Codable, Sendable {
    /// The permission ticket string.
    public let ticket: String

    public init(ticket: String) {
        self.ticket = ticket
    }
}
