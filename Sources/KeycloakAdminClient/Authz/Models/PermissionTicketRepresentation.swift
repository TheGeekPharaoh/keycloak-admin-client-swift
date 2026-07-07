/// Representation of a UMA permission ticket stored on the server.
public struct PermissionTicketRepresentation: Codable, Sendable {
    public var id: String?
    public var owner: String?
    public var ownerName: String?
    public var requester: String?
    public var requesterName: String?
    public var resource: String?
    public var resourceName: String?
    public var scope: String?
    public var scopeName: String?
    public var granted: Bool?

    public init(
        id: String? = nil,
        owner: String? = nil,
        ownerName: String? = nil,
        requester: String? = nil,
        requesterName: String? = nil,
        resource: String? = nil,
        resourceName: String? = nil,
        scope: String? = nil,
        scopeName: String? = nil,
        granted: Bool? = nil
    ) {
        self.id = id
        self.owner = owner
        self.ownerName = ownerName
        self.requester = requester
        self.requesterName = requesterName
        self.resource = resource
        self.resourceName = resourceName
        self.scope = scope
        self.scopeName = scopeName
        self.granted = granted
    }
}
