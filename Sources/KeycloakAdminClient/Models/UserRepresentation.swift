import Foundation

// MARK: - UserProfileMetadata Supporting Types

/// A type-erased JSON value for representing heterogeneous dictionaries from Keycloak's API.
/// Used in `UserProfileAttributeMetadata` for annotations and validator configurations.
public enum JSONValue: Codable, Sendable, Equatable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case array([JSONValue])
    case object([String: JSONValue])
    case null

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
        } else if let boolValue = try? container.decode(Bool.self) {
            self = .bool(boolValue)
        } else if let intValue = try? container.decode(Int.self) {
            self = .int(intValue)
        } else if let doubleValue = try? container.decode(Double.self) {
            self = .double(doubleValue)
        } else if let stringValue = try? container.decode(String.self) {
            self = .string(stringValue)
        } else if let arrayValue = try? container.decode([JSONValue].self) {
            self = .array(arrayValue)
        } else if let objectValue = try? container.decode([String: JSONValue].self) {
            self = .object(objectValue)
        } else {
            throw DecodingError.typeMismatch(
                JSONValue.self,
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unable to decode JSONValue")
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value):
            try container.encode(value)
        case .int(let value):
            try container.encode(value)
        case .double(let value):
            try container.encode(value)
        case .bool(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        case .object(let value):
            try container.encode(value)
        case .null:
            try container.encodeNil()
        }
    }
}

/// Metadata about a user profile attribute group. Maps to Java's `UserProfileAttributeGroupMetadata`.
public struct UserProfileAttributeGroupMetadata: Codable, Sendable {
    public var name: String?
    public var displayHeader: String?
    public var displayDescription: String?
    public var annotations: [String: JSONValue]?

    public init(
        name: String? = nil,
        displayHeader: String? = nil,
        displayDescription: String? = nil,
        annotations: [String: JSONValue]? = nil
    ) {
        self.name = name
        self.displayHeader = displayHeader
        self.displayDescription = displayDescription
        self.annotations = annotations
    }
}

/// Metadata about a single user profile attribute. Maps to Java's `UserProfileAttributeMetadata`.
public struct UserProfileAttributeMetadata: Codable, Sendable {
    public var name: String?
    public var displayName: String?
    public var required: Bool?
    public var readOnly: Bool?
    public var annotations: [String: JSONValue]?
    public var validators: [String: [String: JSONValue]]?
    public var group: String?
    public var multivalued: Bool?
    public var defaultValue: String?

    public init(
        name: String? = nil,
        displayName: String? = nil,
        required: Bool? = nil,
        readOnly: Bool? = nil,
        annotations: [String: JSONValue]? = nil,
        validators: [String: [String: JSONValue]]? = nil,
        group: String? = nil,
        multivalued: Bool? = nil,
        defaultValue: String? = nil
    ) {
        self.name = name
        self.displayName = displayName
        self.required = required
        self.readOnly = readOnly
        self.annotations = annotations
        self.validators = validators
        self.group = group
        self.multivalued = multivalued
        self.defaultValue = defaultValue
    }
}

/// Metadata about the user profile configuration. Maps to Java's `UserProfileMetadata`.
public struct UserProfileMetadata: Codable, Sendable {
    public var attributes: [UserProfileAttributeMetadata]?
    public var groups: [UserProfileAttributeGroupMetadata]?

    public init(
        attributes: [UserProfileAttributeMetadata]? = nil,
        groups: [UserProfileAttributeGroupMetadata]? = nil
    ) {
        self.attributes = attributes
        self.groups = groups
    }
}

// MARK: - UserRepresentation

/// Represents a Keycloak user. Maps to Java's `UserRepresentation` and `AbstractUserRepresentation`.
public struct UserRepresentation: Codable, Sendable {
    // MARK: Fields from AbstractUserRepresentation
    public var id: String?
    public var username: String?
    public var firstName: String?
    public var lastName: String?
    public var email: String?
    public var emailVerified: Bool?
    public var enabled: Bool?
    public var attributes: [String: [String]]?

    // MARK: Fields from UserRepresentation
    public var createdTimestamp: Int64?
    public var federationLink: String?
    public var serviceAccountClientId: String?
    public var credentials: [CredentialRepresentation]?
    public var disableableCredentialTypes: [String]?
    public var requiredActions: [String]?
    public var federatedIdentities: [FederatedIdentityRepresentation]?
    public var realmRoles: [String]?
    public var clientRoles: [String: [String]]?
    public var clientConsents: [UserConsentRepresentation]?
    public var notBefore: Int?
    public var groups: [String]?
    public var access: [String: Bool]?
    public var userProfileMetadata: UserProfileMetadata?

    public init(
        id: String? = nil,
        username: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        email: String? = nil,
        emailVerified: Bool? = nil,
        enabled: Bool? = nil,
        attributes: [String: [String]]? = nil,
        createdTimestamp: Int64? = nil,
        federationLink: String? = nil,
        serviceAccountClientId: String? = nil,
        credentials: [CredentialRepresentation]? = nil,
        disableableCredentialTypes: [String]? = nil,
        requiredActions: [String]? = nil,
        federatedIdentities: [FederatedIdentityRepresentation]? = nil,
        realmRoles: [String]? = nil,
        clientRoles: [String: [String]]? = nil,
        clientConsents: [UserConsentRepresentation]? = nil,
        notBefore: Int? = nil,
        groups: [String]? = nil,
        access: [String: Bool]? = nil,
        userProfileMetadata: UserProfileMetadata? = nil
    ) {
        self.id = id
        self.username = username
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.emailVerified = emailVerified
        self.enabled = enabled
        self.attributes = attributes
        self.createdTimestamp = createdTimestamp
        self.federationLink = federationLink
        self.serviceAccountClientId = serviceAccountClientId
        self.credentials = credentials
        self.disableableCredentialTypes = disableableCredentialTypes
        self.requiredActions = requiredActions
        self.federatedIdentities = federatedIdentities
        self.realmRoles = realmRoles
        self.clientRoles = clientRoles
        self.clientConsents = clientConsents
        self.notBefore = notBefore
        self.groups = groups
        self.access = access
        self.userProfileMetadata = userProfileMetadata
    }
}
