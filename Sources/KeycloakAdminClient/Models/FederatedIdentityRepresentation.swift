import Foundation

/// Represents a federated identity link for a user. Maps to Java's `FederatedIdentityRepresentation`.
public struct FederatedIdentityRepresentation: Codable, Sendable {
    public var identityProvider: String?
    public var userId: String?
    public var userName: String?

    public init(
        identityProvider: String? = nil,
        userId: String? = nil,
        userName: String? = nil
    ) {
        self.identityProvider = identityProvider
        self.userId = userId
        self.userName = userName
    }
}
