import Foundation

/// Represents the complete roles configuration for a realm. Maps to Java's `RolesRepresentation`.
public struct RolesRepresentation: Codable, Sendable {
    /// Realm-level roles.
    public var realm: [RoleRepresentation]?

    /// Client-level roles keyed by client ID.
    public var client: [String: [RoleRepresentation]]?

    /// Deprecated. Use `client` instead. Kept for backwards compatibility.
    @available(*, deprecated, message: "Use 'client' instead")
    public var application: [String: [RoleRepresentation]]?

    public init(
        realm: [RoleRepresentation]? = nil,
        client: [String: [RoleRepresentation]]? = nil,
        application: [String: [RoleRepresentation]]? = nil
    ) {
        self.realm = realm
        self.client = client
        self.application = application
    }
}
