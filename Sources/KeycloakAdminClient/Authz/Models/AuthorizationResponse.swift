/// Represents the response from a UMA authorization request containing the RPT.
public struct AuthorizationResponse: Codable, Sendable {
    /// The Requesting Party Token (RPT), mapped from the JSON key `access_token`.
    public let token: String?

    /// Whether this is an upgraded RPT.
    public let upgraded: Bool?

    enum CodingKeys: String, CodingKey {
        case token = "access_token"
        case upgraded
    }

    public init(token: String? = nil, upgraded: Bool? = nil) {
        self.token = token
        self.upgraded = upgraded
    }
}
