import Foundation

/// Represents a partial import request for users, groups, clients, roles, and identity providers.
/// Maps to Java's `PartialImportRepresentation`.
public struct PartialImportRepresentation: Codable, Sendable {
    /// The conflict resolution policy for partial imports.
    public enum Policy: String, Codable, Sendable {
        case skip = "SKIP"
        case overwrite = "OVERWRITE"
        case fail = "FAIL"
    }

    public var policy: Policy?
    public var ifResourceExists: String?
    public var users: [UserRepresentation]?
    public var groups: [GroupRepresentation]?
    public var clients: [ClientRepresentation]?
    public var identityProviders: [IdentityProviderRepresentation]?
    public var identityProviderMappers: [IdentityProviderMapperRepresentation]?
    public var roles: RolesRepresentation?

    public init(
        policy: Policy? = nil,
        ifResourceExists: String? = nil,
        users: [UserRepresentation]? = nil,
        groups: [GroupRepresentation]? = nil,
        clients: [ClientRepresentation]? = nil,
        identityProviders: [IdentityProviderRepresentation]? = nil,
        identityProviderMappers: [IdentityProviderMapperRepresentation]? = nil,
        roles: RolesRepresentation? = nil
    ) {
        self.policy = policy
        self.ifResourceExists = ifResourceExists
        self.users = users
        self.groups = groups
        self.clients = clients
        self.identityProviders = identityProviders
        self.identityProviderMappers = identityProviderMappers
        self.roles = roles
    }
}
