import Foundation

/// Represents an identity provider configuration. Maps to Java's `IdentityProviderRepresentation`.
public struct IdentityProviderRepresentation: Codable, Sendable {
    public var alias: String?
    public var displayName: String?
    public var internalId: String?
    public var providerId: String?
    public var enabled: Bool?
    public var trustEmail: Bool?
    public var storeToken: Bool?
    public var addReadTokenRoleOnCreate: Bool?
    public var authenticateByDefault: Bool?
    public var linkOnly: Bool?
    public var hideOnLogin: Bool?
    public var firstBrokerLoginFlowAlias: String?
    public var postBrokerLoginFlowAlias: String?
    public var organizationId: String?
    public var config: [String: String]?

    public init(
        alias: String? = nil,
        displayName: String? = nil,
        internalId: String? = nil,
        providerId: String? = nil,
        enabled: Bool? = nil,
        trustEmail: Bool? = nil,
        storeToken: Bool? = nil,
        addReadTokenRoleOnCreate: Bool? = nil,
        authenticateByDefault: Bool? = nil,
        linkOnly: Bool? = nil,
        hideOnLogin: Bool? = nil,
        firstBrokerLoginFlowAlias: String? = nil,
        postBrokerLoginFlowAlias: String? = nil,
        organizationId: String? = nil,
        config: [String: String]? = nil
    ) {
        self.alias = alias
        self.displayName = displayName
        self.internalId = internalId
        self.providerId = providerId
        self.enabled = enabled
        self.trustEmail = trustEmail
        self.storeToken = storeToken
        self.addReadTokenRoleOnCreate = addReadTokenRoleOnCreate
        self.authenticateByDefault = authenticateByDefault
        self.linkOnly = linkOnly
        self.hideOnLogin = hideOnLogin
        self.firstBrokerLoginFlowAlias = firstBrokerLoginFlowAlias
        self.postBrokerLoginFlowAlias = postBrokerLoginFlowAlias
        self.organizationId = organizationId
        self.config = config
    }
}
