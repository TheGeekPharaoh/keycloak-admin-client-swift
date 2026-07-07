import Foundation

/// Represents a protocol mapper configuration. Maps to Java's `ProtocolMapperRepresentation`.
public struct ProtocolMapperRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var `protocol`: String?
    public var protocolMapper: String?
    public var consentRequired: Bool?
    public var config: [String: String]?

    public init(
        id: String? = nil,
        name: String? = nil,
        protocol: String? = nil,
        protocolMapper: String? = nil,
        consentRequired: Bool? = nil,
        config: [String: String]? = nil
    ) {
        self.id = id
        self.name = name
        self.`protocol` = `protocol`
        self.protocolMapper = protocolMapper
        self.consentRequired = consentRequired
        self.config = config
    }
}
