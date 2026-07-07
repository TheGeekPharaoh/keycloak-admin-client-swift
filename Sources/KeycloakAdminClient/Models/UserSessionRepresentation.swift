import Foundation

public struct UserSessionRepresentation: Codable, Sendable {
    public var id: String?
    public var username: String?
    public var userId: String?
    public var ipAddress: String?
    public var start: Int64?
    public var lastAccess: Int64?
    public var rememberMe: Bool?
    public var transientUser: Bool?
    public var clients: [String: String]?

    public init(
        id: String? = nil,
        username: String? = nil,
        userId: String? = nil,
        ipAddress: String? = nil,
        start: Int64? = nil,
        lastAccess: Int64? = nil,
        rememberMe: Bool? = nil,
        transientUser: Bool? = nil,
        clients: [String: String]? = nil
    ) {
        self.id = id
        self.username = username
        self.userId = userId
        self.ipAddress = ipAddress
        self.start = start
        self.lastAccess = lastAccess
        self.rememberMe = rememberMe
        self.transientUser = transientUser
        self.clients = clients
    }
}
