import Foundation

/// Represents management permission settings. Maps to Java's `ManagementPermissionRepresentation`.
public struct ManagementPermissionRepresentation: Codable, Sendable {
    public var enabled: Bool?

    public init(
        enabled: Bool? = nil
    ) {
        self.enabled = enabled
    }
}

/// Represents a management permission reference. Maps to Java's `ManagementPermissionReference`.
public struct ManagementPermissionReference: Codable, Sendable {
    public var enabled: Bool?
    public var resource: String?
    public var scopePermissions: [String: String]?

    public init(
        enabled: Bool? = nil,
        resource: String? = nil,
        scopePermissions: [String: String]? = nil
    ) {
        self.enabled = enabled
        self.resource = resource
        self.scopePermissions = scopePermissions
    }
}
