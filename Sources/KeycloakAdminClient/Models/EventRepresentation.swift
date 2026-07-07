import Foundation

public struct EventRepresentation: Codable, Sendable {
    public var time: Int64?
    public var type: String?
    public var realmId: String?
    public var clientId: String?
    public var userId: String?
    public var sessionId: String?
    public var ipAddress: String?
    public var error: String?
    public var details: [String: String]?

    public init(
        time: Int64? = nil,
        type: String? = nil,
        realmId: String? = nil,
        clientId: String? = nil,
        userId: String? = nil,
        sessionId: String? = nil,
        ipAddress: String? = nil,
        error: String? = nil,
        details: [String: String]? = nil
    ) {
        self.time = time
        self.type = type
        self.realmId = realmId
        self.clientId = clientId
        self.userId = userId
        self.sessionId = sessionId
        self.ipAddress = ipAddress
        self.error = error
        self.details = details
    }
}

public struct AdminEventRepresentation: Codable, Sendable {
    public var time: Int64?
    public var realmId: String?
    public var authDetails: AuthDetailsRepresentation?
    public var operationType: String?
    public var resourceType: String?
    public var resourcePath: String?
    public var representation: String?
    public var error: String?

    public init(
        time: Int64? = nil,
        realmId: String? = nil,
        authDetails: AuthDetailsRepresentation? = nil,
        operationType: String? = nil,
        resourceType: String? = nil,
        resourcePath: String? = nil,
        representation: String? = nil,
        error: String? = nil
    ) {
        self.time = time
        self.realmId = realmId
        self.authDetails = authDetails
        self.operationType = operationType
        self.resourceType = resourceType
        self.resourcePath = resourcePath
        self.representation = representation
        self.error = error
    }
}

public struct AuthDetailsRepresentation: Codable, Sendable {
    public var realmId: String?
    public var clientId: String?
    public var userId: String?
    public var ipAddress: String?

    public init(
        realmId: String? = nil,
        clientId: String? = nil,
        userId: String? = nil,
        ipAddress: String? = nil
    ) {
        self.realmId = realmId
        self.clientId = clientId
        self.userId = userId
        self.ipAddress = ipAddress
    }
}
