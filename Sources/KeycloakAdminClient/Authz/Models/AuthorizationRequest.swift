/// A request to obtain an RPT (Requesting Party Token) via the UMA grant type.
public struct AuthorizationRequest: Codable, Sendable {
    public var audience: String?
    public var ticket: String?
    public var claimToken: String?
    public var claimTokenFormat: String?
    public var pct: String?
    public var rpt: String?
    public var scope: String?
    public var subjectToken: String?
    public var metadata: Metadata?

    /// Metadata controlling the authorization response.
    public struct Metadata: Codable, Sendable {
        public var responseMode: String?
        public var includeResourceName: Bool?
        public var limit: Int?

        public init(
            responseMode: String? = nil,
            includeResourceName: Bool? = nil,
            limit: Int? = nil
        ) {
            self.responseMode = responseMode
            self.includeResourceName = includeResourceName
            self.limit = limit
        }
    }

    public init(
        audience: String? = nil,
        ticket: String? = nil,
        claimToken: String? = nil,
        claimTokenFormat: String? = nil,
        pct: String? = nil,
        rpt: String? = nil,
        scope: String? = nil,
        subjectToken: String? = nil,
        metadata: Metadata? = nil
    ) {
        self.audience = audience
        self.ticket = ticket
        self.claimToken = claimToken
        self.claimTokenFormat = claimTokenFormat
        self.pct = pct
        self.rpt = rpt
        self.scope = scope
        self.subjectToken = subjectToken
        self.metadata = metadata
    }
}
