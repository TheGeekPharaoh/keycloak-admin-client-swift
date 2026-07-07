/// Represents a granted permission in an RPT response.
public struct Permission: Codable, Sendable {
    /// The resource identifier.
    public var resourceId: String?

    /// The resource name.
    public var resourceName: String?

    /// Granted scopes.
    public var scopes: [String]?

    /// Claims associated with this permission.
    public var claims: [String: [String]]?

    enum CodingKeys: String, CodingKey {
        case resourceId = "rsid"
        case resourceName = "rsname"
        case scopes
        case claims
    }

    public init(
        resourceId: String? = nil,
        resourceName: String? = nil,
        scopes: [String]? = nil,
        claims: [String: [String]]? = nil
    ) {
        self.resourceId = resourceId
        self.resourceName = resourceName
        self.scopes = scopes
        self.claims = claims
    }
}
