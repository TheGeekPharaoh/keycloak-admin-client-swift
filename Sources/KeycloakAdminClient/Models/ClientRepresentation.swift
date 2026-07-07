import Foundation

/// Represents a Keycloak client (application). Maps to Java's `ClientRepresentation`.
public struct ClientRepresentation: Codable, Sendable {
    public var id: String?
    public var clientId: String?
    public var name: String?
    public var description: String?
    public var type: String?
    public var rootUrl: String?
    public var adminUrl: String?
    public var baseUrl: String?
    public var enabled: Bool?
    public var alwaysDisplayInConsole: Bool?
    public var clientAuthenticatorType: String?
    public var secret: String?
    public var registrationAccessToken: String?
    public var redirectUris: [String]?
    public var webOrigins: [String]?
    public var notBefore: Int?
    public var bearerOnly: Bool?
    public var consentRequired: Bool?
    public var standardFlowEnabled: Bool?
    public var implicitFlowEnabled: Bool?
    public var directAccessGrantsEnabled: Bool?
    public var serviceAccountsEnabled: Bool?
    public var authorizationServicesEnabled: Bool?
    public var publicClient: Bool?
    public var frontchannelLogout: Bool?
    public var `protocol`: String?
    public var attributes: [String: String]?
    public var authenticationFlowBindingOverrides: [String: String]?
    public var fullScopeAllowed: Bool?
    public var nodeReRegistrationTimeout: Int?
    public var registeredNodes: [String: Int]?
    public var protocolMappers: [ProtocolMapperRepresentation]?
    public var defaultClientScopes: [String]?
    public var optionalClientScopes: [String]?
    public var authorizationSettings: ResourceServerRepresentation?
    public var access: [String: Bool]?
    public var origin: String?
    public var surrogateAuthRequired: Bool?

    public init(
        id: String? = nil,
        clientId: String? = nil,
        name: String? = nil,
        description: String? = nil,
        type: String? = nil,
        rootUrl: String? = nil,
        adminUrl: String? = nil,
        baseUrl: String? = nil,
        enabled: Bool? = nil,
        alwaysDisplayInConsole: Bool? = nil,
        clientAuthenticatorType: String? = nil,
        secret: String? = nil,
        registrationAccessToken: String? = nil,
        redirectUris: [String]? = nil,
        webOrigins: [String]? = nil,
        notBefore: Int? = nil,
        bearerOnly: Bool? = nil,
        consentRequired: Bool? = nil,
        standardFlowEnabled: Bool? = nil,
        implicitFlowEnabled: Bool? = nil,
        directAccessGrantsEnabled: Bool? = nil,
        serviceAccountsEnabled: Bool? = nil,
        authorizationServicesEnabled: Bool? = nil,
        publicClient: Bool? = nil,
        frontchannelLogout: Bool? = nil,
        protocol: String? = nil,
        attributes: [String: String]? = nil,
        authenticationFlowBindingOverrides: [String: String]? = nil,
        fullScopeAllowed: Bool? = nil,
        nodeReRegistrationTimeout: Int? = nil,
        registeredNodes: [String: Int]? = nil,
        protocolMappers: [ProtocolMapperRepresentation]? = nil,
        defaultClientScopes: [String]? = nil,
        optionalClientScopes: [String]? = nil,
        authorizationSettings: ResourceServerRepresentation? = nil,
        access: [String: Bool]? = nil,
        origin: String? = nil,
        surrogateAuthRequired: Bool? = nil
    ) {
        self.id = id
        self.clientId = clientId
        self.name = name
        self.description = description
        self.type = type
        self.rootUrl = rootUrl
        self.adminUrl = adminUrl
        self.baseUrl = baseUrl
        self.enabled = enabled
        self.alwaysDisplayInConsole = alwaysDisplayInConsole
        self.clientAuthenticatorType = clientAuthenticatorType
        self.secret = secret
        self.registrationAccessToken = registrationAccessToken
        self.redirectUris = redirectUris
        self.webOrigins = webOrigins
        self.notBefore = notBefore
        self.bearerOnly = bearerOnly
        self.consentRequired = consentRequired
        self.standardFlowEnabled = standardFlowEnabled
        self.implicitFlowEnabled = implicitFlowEnabled
        self.directAccessGrantsEnabled = directAccessGrantsEnabled
        self.serviceAccountsEnabled = serviceAccountsEnabled
        self.authorizationServicesEnabled = authorizationServicesEnabled
        self.publicClient = publicClient
        self.frontchannelLogout = frontchannelLogout
        self.`protocol` = `protocol`
        self.attributes = attributes
        self.authenticationFlowBindingOverrides = authenticationFlowBindingOverrides
        self.fullScopeAllowed = fullScopeAllowed
        self.nodeReRegistrationTimeout = nodeReRegistrationTimeout
        self.registeredNodes = registeredNodes
        self.protocolMappers = protocolMappers
        self.defaultClientScopes = defaultClientScopes
        self.optionalClientScopes = optionalClientScopes
        self.authorizationSettings = authorizationSettings
        self.access = access
        self.origin = origin
        self.surrogateAuthRequired = surrogateAuthRequired
    }
}
