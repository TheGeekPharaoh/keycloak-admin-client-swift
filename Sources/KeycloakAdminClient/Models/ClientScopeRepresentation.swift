import Foundation

/// Represents a client scope configuration. Maps to Java's `ClientScopeRepresentation`.
public struct ClientScopeRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var description: String?
    public var `protocol`: String?
    public var attributes: [String: String]?
    public var protocolMappers: [ProtocolMapperRepresentation]?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        protocol: String? = nil,
        attributes: [String: String]? = nil,
        protocolMappers: [ProtocolMapperRepresentation]? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.`protocol` = `protocol`
        self.attributes = attributes
        self.protocolMappers = protocolMappers
    }
}
