/// Represents a UMA user-managed permission policy.
public struct UmaPermissionRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var description: String?
    public var type: String?
    public var scopes: [String]?
    public var roles: [String]?
    public var groups: [String]?
    public var clients: [String]?
    public var condition: String?
    public var users: [String]?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        type: String? = nil,
        scopes: [String]? = nil,
        roles: [String]? = nil,
        groups: [String]? = nil,
        clients: [String]? = nil,
        condition: String? = nil,
        users: [String]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.scopes = scopes
        self.roles = roles
        self.groups = groups
        self.clients = clients
        self.condition = condition
        self.users = users
    }
}
