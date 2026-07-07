import Foundation

/// Represents an authentication flow. Maps to Java's `AuthenticationFlowRepresentation`.
public struct AuthenticationFlowRepresentation: Codable, Sendable {
    public var id: String?
    public var alias: String?
    public var description: String?
    public var providerId: String?
    public var topLevel: Bool?
    public var builtIn: Bool?
    public var authenticationExecutions: [AuthenticationExecutionExportRepresentation]?

    public init(
        id: String? = nil,
        alias: String? = nil,
        description: String? = nil,
        providerId: String? = nil,
        topLevel: Bool? = nil,
        builtIn: Bool? = nil,
        authenticationExecutions: [AuthenticationExecutionExportRepresentation]? = nil
    ) {
        self.id = id
        self.alias = alias
        self.description = description
        self.providerId = providerId
        self.topLevel = topLevel
        self.builtIn = builtIn
        self.authenticationExecutions = authenticationExecutions
    }
}

/// Represents an authentication execution within a flow. Maps to Java's `AuthenticationExecutionExportRepresentation`.
public struct AuthenticationExecutionExportRepresentation: Codable, Sendable {
    public var authenticatorConfig: String?
    public var authenticator: String?
    public var authenticatorFlow: Bool?
    public var requirement: String?
    public var priority: Int?
    /// Note: This is a known misspelling preserved from the Java source for compatibility.
    public var autheticatorFlow: Bool?
    public var flowAlias: String?
    public var userSetupAllowed: Bool?

    public init(
        authenticatorConfig: String? = nil,
        authenticator: String? = nil,
        authenticatorFlow: Bool? = nil,
        requirement: String? = nil,
        priority: Int? = nil,
        autheticatorFlow: Bool? = nil,
        flowAlias: String? = nil,
        userSetupAllowed: Bool? = nil
    ) {
        self.authenticatorConfig = authenticatorConfig
        self.authenticator = authenticator
        self.authenticatorFlow = authenticatorFlow
        self.requirement = requirement
        self.priority = priority
        self.autheticatorFlow = autheticatorFlow
        self.flowAlias = flowAlias
        self.userSetupAllowed = userSetupAllowed
    }
}
