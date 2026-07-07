import Foundation

/// Represents a user's consent granted to a client. Maps to Java's `UserConsentRepresentation`.
public struct UserConsentRepresentation: Codable, Sendable {
    public var clientId: String?
    public var grantedClientScopes: [String]?
    public var createdDate: Int64?
    public var lastUpdatedDate: Int64?

    public init(
        clientId: String? = nil,
        grantedClientScopes: [String]? = nil,
        createdDate: Int64? = nil,
        lastUpdatedDate: Int64? = nil
    ) {
        self.clientId = clientId
        self.grantedClientScopes = grantedClientScopes
        self.createdDate = createdDate
        self.lastUpdatedDate = lastUpdatedDate
    }
}
