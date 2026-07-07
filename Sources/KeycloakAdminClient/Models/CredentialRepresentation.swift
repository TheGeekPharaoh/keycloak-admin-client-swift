import Foundation

/// Represents a user credential in Keycloak (passwords, OTP devices, etc.).
/// Maps to Java's `CredentialRepresentation`.
public struct CredentialRepresentation: Codable, Sendable {
    public var id: String?
    public var type: String?
    public var userLabel: String?
    public var createdDate: Int64?
    public var secretData: String?
    public var credentialData: String?
    public var priority: Int?
    public var value: String?
    public var temporary: Bool?

    // Deprecated fields retained for backwards compatibility
    public var device: String?
    public var hashedSaltedValue: String?
    public var salt: String?
    public var hashIterations: Int?
    public var counter: Int?
    public var algorithm: String?
    public var digits: Int?
    public var period: Int?
    public var config: [String: String]?

    public init(
        id: String? = nil,
        type: String? = nil,
        userLabel: String? = nil,
        createdDate: Int64? = nil,
        secretData: String? = nil,
        credentialData: String? = nil,
        priority: Int? = nil,
        value: String? = nil,
        temporary: Bool? = nil,
        device: String? = nil,
        hashedSaltedValue: String? = nil,
        salt: String? = nil,
        hashIterations: Int? = nil,
        counter: Int? = nil,
        algorithm: String? = nil,
        digits: Int? = nil,
        period: Int? = nil,
        config: [String: String]? = nil
    ) {
        self.id = id
        self.type = type
        self.userLabel = userLabel
        self.createdDate = createdDate
        self.secretData = secretData
        self.credentialData = credentialData
        self.priority = priority
        self.value = value
        self.temporary = temporary
        self.device = device
        self.hashedSaltedValue = hashedSaltedValue
        self.salt = salt
        self.hashIterations = hashIterations
        self.counter = counter
        self.algorithm = algorithm
        self.digits = digits
        self.period = period
        self.config = config
    }
}
