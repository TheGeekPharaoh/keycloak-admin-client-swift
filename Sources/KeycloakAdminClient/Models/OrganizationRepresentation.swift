import Foundation

public struct OrganizationRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var alias: String?
    public var enabled: Bool?
    public var description: String?
    public var redirectUrl: String?
    public var attributes: [String: [String]]?
    public var domains: [OrganizationDomainRepresentation]?
    public var members: [MemberRepresentation]?
    public var identityProviders: [IdentityProviderRepresentation]?

    public init(
        id: String? = nil,
        name: String? = nil,
        alias: String? = nil,
        enabled: Bool? = nil,
        description: String? = nil,
        redirectUrl: String? = nil,
        attributes: [String: [String]]? = nil,
        domains: [OrganizationDomainRepresentation]? = nil,
        members: [MemberRepresentation]? = nil,
        identityProviders: [IdentityProviderRepresentation]? = nil
    ) {
        self.id = id
        self.name = name
        self.alias = alias
        self.enabled = enabled
        self.description = description
        self.redirectUrl = redirectUrl
        self.attributes = attributes
        self.domains = domains
        self.members = members
        self.identityProviders = identityProviders
    }
}

public struct OrganizationDomainRepresentation: Codable, Sendable {
    public var name: String?
    public var verified: Bool?

    public init(
        name: String? = nil,
        verified: Bool? = nil
    ) {
        self.name = name
        self.verified = verified
    }
}

public struct MemberRepresentation: Codable, Sendable {
    public var id: String?
    public var username: String?
    public var firstName: String?
    public var lastName: String?
    public var email: String?
    public var emailVerified: Bool?
    public var enabled: Bool?
    public var attributes: [String: [String]]?
    public var membershipType: String?

    public init(
        id: String? = nil,
        username: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        email: String? = nil,
        emailVerified: Bool? = nil,
        enabled: Bool? = nil,
        attributes: [String: [String]]? = nil,
        membershipType: String? = nil
    ) {
        self.id = id
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.emailVerified = emailVerified
        self.enabled = enabled
        self.attributes = attributes
        self.membershipType = membershipType
    }
}
