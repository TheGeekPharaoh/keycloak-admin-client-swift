import Foundation

/// Represents an identity provider mapper configuration. Maps to Java's `IdentityProviderMapperRepresentation`.
public struct IdentityProviderMapperRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var identityProviderAlias: String?
    public var identityProviderMapper: String?
    public var config: [String: String]?

    public init(
        id: String? = nil,
        name: String? = nil,
        identityProviderAlias: String? = nil,
        identityProviderMapper: String? = nil,
        config: [String: String]? = nil
    ) {
        self.id = id
        self.name = name
        self.identityProviderAlias = identityProviderAlias
        self.identityProviderMapper = identityProviderMapper
        self.config = config
    }
}
