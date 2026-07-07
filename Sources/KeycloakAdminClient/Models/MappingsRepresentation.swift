import Foundation

/// Represents all role mappings for a user or group. Maps to Java's `MappingsRepresentation`.
public struct MappingsRepresentation: Codable, Sendable {
    public var realmMappings: [RoleRepresentation]?
    public var clientMappings: [String: ClientMappingsRepresentation]?

    public init(
        realmMappings: [RoleRepresentation]? = nil,
        clientMappings: [String: ClientMappingsRepresentation]? = nil
    ) {
        self.realmMappings = realmMappings
        self.clientMappings = clientMappings
    }
}

/// Represents client-level role mappings. Maps to Java's `ClientMappingsRepresentation`.
public struct ClientMappingsRepresentation: Codable, Sendable {
    public var id: String?
    public var client: String?
    public var mappings: [RoleRepresentation]?

    public init(
        id: String? = nil,
        client: String? = nil,
        mappings: [RoleRepresentation]? = nil
    ) {
        self.id = id
        self.client = client
        self.mappings = mappings
    }
}
