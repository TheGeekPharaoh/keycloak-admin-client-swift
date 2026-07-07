import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Equatable conformances for test assertions

extension UserRepresentation: Equatable {
    public static func == (lhs: UserRepresentation, rhs: UserRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.username == rhs.username
            && lhs.firstName == rhs.firstName
            && lhs.lastName == rhs.lastName
            && lhs.email == rhs.email
            && lhs.emailVerified == rhs.emailVerified
            && lhs.enabled == rhs.enabled
            && lhs.attributes == rhs.attributes
            && lhs.createdTimestamp == rhs.createdTimestamp
            && lhs.federationLink == rhs.federationLink
            && lhs.serviceAccountClientId == rhs.serviceAccountClientId
            && lhs.credentials == rhs.credentials
            && lhs.disableableCredentialTypes == rhs.disableableCredentialTypes
            && lhs.requiredActions == rhs.requiredActions
            && lhs.federatedIdentities == rhs.federatedIdentities
            && lhs.realmRoles == rhs.realmRoles
            && lhs.clientRoles == rhs.clientRoles
            && lhs.clientConsents == rhs.clientConsents
            && lhs.notBefore == rhs.notBefore
            && lhs.groups == rhs.groups
            && lhs.access == rhs.access
            && lhs.userProfileMetadata == rhs.userProfileMetadata
    }
}

extension CredentialRepresentation: Equatable {
    public static func == (lhs: CredentialRepresentation, rhs: CredentialRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.type == rhs.type
            && lhs.userLabel == rhs.userLabel
            && lhs.createdDate == rhs.createdDate
            && lhs.secretData == rhs.secretData
            && lhs.credentialData == rhs.credentialData
            && lhs.priority == rhs.priority
            && lhs.value == rhs.value
            && lhs.temporary == rhs.temporary
            && lhs.device == rhs.device
            && lhs.hashedSaltedValue == rhs.hashedSaltedValue
            && lhs.salt == rhs.salt
            && lhs.hashIterations == rhs.hashIterations
            && lhs.counter == rhs.counter
            && lhs.algorithm == rhs.algorithm
            && lhs.digits == rhs.digits
            && lhs.period == rhs.period
            && lhs.config == rhs.config
    }
}

extension FederatedIdentityRepresentation: Equatable {
    public static func == (lhs: FederatedIdentityRepresentation, rhs: FederatedIdentityRepresentation) -> Bool {
        lhs.identityProvider == rhs.identityProvider
            && lhs.userId == rhs.userId
            && lhs.userName == rhs.userName
    }
}

extension UserConsentRepresentation: Equatable {
    public static func == (lhs: UserConsentRepresentation, rhs: UserConsentRepresentation) -> Bool {
        lhs.clientId == rhs.clientId
            && lhs.grantedClientScopes == rhs.grantedClientScopes
            && lhs.createdDate == rhs.createdDate
            && lhs.lastUpdatedDate == rhs.lastUpdatedDate
    }
}

extension UserProfileMetadata: Equatable {
    public static func == (lhs: UserProfileMetadata, rhs: UserProfileMetadata) -> Bool {
        lhs.attributes == rhs.attributes
            && lhs.groups == rhs.groups
    }
}

extension UserProfileAttributeMetadata: Equatable {
    public static func == (lhs: UserProfileAttributeMetadata, rhs: UserProfileAttributeMetadata) -> Bool {
        lhs.name == rhs.name
            && lhs.displayName == rhs.displayName
            && lhs.required == rhs.required
            && lhs.readOnly == rhs.readOnly
            && lhs.annotations == rhs.annotations
            && lhs.validators == rhs.validators
            && lhs.group == rhs.group
            && lhs.multivalued == rhs.multivalued
            && lhs.defaultValue == rhs.defaultValue
    }
}

extension UserProfileAttributeGroupMetadata: Equatable {
    public static func == (lhs: UserProfileAttributeGroupMetadata, rhs: UserProfileAttributeGroupMetadata) -> Bool {
        lhs.name == rhs.name
            && lhs.displayHeader == rhs.displayHeader
            && lhs.displayDescription == rhs.displayDescription
            && lhs.annotations == rhs.annotations
    }
}

extension GroupRepresentation: Equatable {
    public static func == (lhs: GroupRepresentation, rhs: GroupRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.path == rhs.path
            && lhs.parentId == rhs.parentId
            && lhs.subGroupCount == rhs.subGroupCount
            && lhs.subGroups == rhs.subGroups
            && lhs.attributes == rhs.attributes
            && lhs.realmRoles == rhs.realmRoles
            && lhs.clientRoles == rhs.clientRoles
            && lhs.access == rhs.access
    }
}

extension RoleRepresentation: Equatable {
    public static func == (lhs: RoleRepresentation, rhs: RoleRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.composite == rhs.composite
            && lhs.clientRole == rhs.clientRole
            && lhs.composites == rhs.composites
            && lhs.containerId == rhs.containerId
            && lhs.attributes == rhs.attributes
    }
}

extension RoleRepresentation.Composites: Equatable {
    public static func == (lhs: RoleRepresentation.Composites, rhs: RoleRepresentation.Composites) -> Bool {
        lhs.realm == rhs.realm
            && lhs.client == rhs.client
    }
}

extension RealmRepresentation: Equatable {
    public static func == (lhs: RealmRepresentation, rhs: RealmRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.realm == rhs.realm
            && lhs.displayName == rhs.displayName
            && lhs.displayNameHtml == rhs.displayNameHtml
            && lhs.enabled == rhs.enabled
            && lhs.sslRequired == rhs.sslRequired
            && lhs.registrationAllowed == rhs.registrationAllowed
            && lhs.registrationEmailAsUsername == rhs.registrationEmailAsUsername
            && lhs.rememberMe == rhs.rememberMe
            && lhs.verifyEmail == rhs.verifyEmail
            && lhs.loginWithEmailAllowed == rhs.loginWithEmailAllowed
            && lhs.duplicateEmailsAllowed == rhs.duplicateEmailsAllowed
            && lhs.resetPasswordAllowed == rhs.resetPasswordAllowed
            && lhs.editUsernameAllowed == rhs.editUsernameAllowed
            && lhs.bruteForceProtected == rhs.bruteForceProtected
            && lhs.permanentLockout == rhs.permanentLockout
            && lhs.maxTemporaryLockouts == rhs.maxTemporaryLockouts
            && lhs.maxFailureWaitSeconds == rhs.maxFailureWaitSeconds
            && lhs.minimumQuickLoginWaitSeconds == rhs.minimumQuickLoginWaitSeconds
            && lhs.waitIncrementSeconds == rhs.waitIncrementSeconds
            && lhs.quickLoginCheckMilliSeconds == rhs.quickLoginCheckMilliSeconds
            && lhs.maxDeltaTimeSeconds == rhs.maxDeltaTimeSeconds
            && lhs.failureFactor == rhs.failureFactor
            && lhs.notBefore == rhs.notBefore
            && lhs.defaultSignatureAlgorithm == rhs.defaultSignatureAlgorithm
            && lhs.revokeRefreshToken == rhs.revokeRefreshToken
            && lhs.refreshTokenMaxReuse == rhs.refreshTokenMaxReuse
            && lhs.ssoSessionIdleTimeout == rhs.ssoSessionIdleTimeout
            && lhs.ssoSessionMaxLifespan == rhs.ssoSessionMaxLifespan
            && lhs.ssoSessionIdleTimeoutRememberMe == rhs.ssoSessionIdleTimeoutRememberMe
            && lhs.ssoSessionMaxLifespanRememberMe == rhs.ssoSessionMaxLifespanRememberMe
            && lhs.offlineSessionIdleTimeout == rhs.offlineSessionIdleTimeout
            && lhs.offlineSessionMaxLifespanEnabled == rhs.offlineSessionMaxLifespanEnabled
            && lhs.offlineSessionMaxLifespan == rhs.offlineSessionMaxLifespan
            && lhs.clientSessionIdleTimeout == rhs.clientSessionIdleTimeout
            && lhs.clientSessionMaxLifespan == rhs.clientSessionMaxLifespan
            && lhs.clientOfflineSessionIdleTimeout == rhs.clientOfflineSessionIdleTimeout
            && lhs.clientOfflineSessionMaxLifespan == rhs.clientOfflineSessionMaxLifespan
            && lhs.accessTokenLifespan == rhs.accessTokenLifespan
            && lhs.accessTokenLifespanForImplicitFlow == rhs.accessTokenLifespanForImplicitFlow
            && lhs.accessCodeLifespan == rhs.accessCodeLifespan
            && lhs.accessCodeLifespanUserAction == rhs.accessCodeLifespanUserAction
            && lhs.accessCodeLifespanLogin == rhs.accessCodeLifespanLogin
            && lhs.actionTokenGeneratedByAdminLifespan == rhs.actionTokenGeneratedByAdminLifespan
            && lhs.actionTokenGeneratedByUserLifespan == rhs.actionTokenGeneratedByUserLifespan
            && lhs.oauth2DeviceCodeLifespan == rhs.oauth2DeviceCodeLifespan
            && lhs.oauth2DevicePollingInterval == rhs.oauth2DevicePollingInterval
            && lhs.passwordPolicy == rhs.passwordPolicy
            && lhs.loginTheme == rhs.loginTheme
            && lhs.accountTheme == rhs.accountTheme
            && lhs.adminTheme == rhs.adminTheme
            && lhs.emailTheme == rhs.emailTheme
            && lhs.eventsEnabled == rhs.eventsEnabled
            && lhs.eventsExpiration == rhs.eventsExpiration
            && lhs.eventsListeners == rhs.eventsListeners
            && lhs.enabledEventTypes == rhs.enabledEventTypes
            && lhs.adminEventsEnabled == rhs.adminEventsEnabled
            && lhs.adminEventsDetailsEnabled == rhs.adminEventsDetailsEnabled
            && lhs.internationalizationEnabled == rhs.internationalizationEnabled
            && lhs.supportedLocales == rhs.supportedLocales
            && lhs.defaultLocale == rhs.defaultLocale
            && lhs.userManagedAccessAllowed == rhs.userManagedAccessAllowed
            && lhs.organizationsEnabled == rhs.organizationsEnabled
            && lhs.adminPermissionsEnabled == rhs.adminPermissionsEnabled
            && lhs.roles == rhs.roles
            && lhs.groups == rhs.groups
            && lhs.defaultRole == rhs.defaultRole
            && lhs.clients == rhs.clients
            && lhs.clientScopes == rhs.clientScopes
            && lhs.users == rhs.users
            && lhs.identityProviders == rhs.identityProviders
            && lhs.identityProviderMappers == rhs.identityProviderMappers
            && lhs.authenticationFlows == rhs.authenticationFlows
            && lhs.requiredActions == rhs.requiredActions
            && lhs.attributes == rhs.attributes
            && lhs.browserSecurityHeaders == rhs.browserSecurityHeaders
            && lhs.smtpServer == rhs.smtpServer
            && lhs.keycloakVersion == rhs.keycloakVersion
    }
}

extension ClientRepresentation: Equatable {
    public static func == (lhs: ClientRepresentation, rhs: ClientRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.clientId == rhs.clientId
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.type == rhs.type
            && lhs.rootUrl == rhs.rootUrl
            && lhs.adminUrl == rhs.adminUrl
            && lhs.baseUrl == rhs.baseUrl
            && lhs.enabled == rhs.enabled
            && lhs.alwaysDisplayInConsole == rhs.alwaysDisplayInConsole
            && lhs.clientAuthenticatorType == rhs.clientAuthenticatorType
            && lhs.secret == rhs.secret
            && lhs.registrationAccessToken == rhs.registrationAccessToken
            && lhs.redirectUris == rhs.redirectUris
            && lhs.webOrigins == rhs.webOrigins
            && lhs.notBefore == rhs.notBefore
            && lhs.bearerOnly == rhs.bearerOnly
            && lhs.consentRequired == rhs.consentRequired
            && lhs.standardFlowEnabled == rhs.standardFlowEnabled
            && lhs.implicitFlowEnabled == rhs.implicitFlowEnabled
            && lhs.directAccessGrantsEnabled == rhs.directAccessGrantsEnabled
            && lhs.serviceAccountsEnabled == rhs.serviceAccountsEnabled
            && lhs.authorizationServicesEnabled == rhs.authorizationServicesEnabled
            && lhs.publicClient == rhs.publicClient
            && lhs.frontchannelLogout == rhs.frontchannelLogout
            && lhs.`protocol` == rhs.`protocol`
            && lhs.attributes == rhs.attributes
            && lhs.authenticationFlowBindingOverrides == rhs.authenticationFlowBindingOverrides
            && lhs.fullScopeAllowed == rhs.fullScopeAllowed
            && lhs.nodeReRegistrationTimeout == rhs.nodeReRegistrationTimeout
            && lhs.registeredNodes == rhs.registeredNodes
            && lhs.protocolMappers == rhs.protocolMappers
            && lhs.defaultClientScopes == rhs.defaultClientScopes
            && lhs.optionalClientScopes == rhs.optionalClientScopes
            && lhs.authorizationSettings == rhs.authorizationSettings
            && lhs.access == rhs.access
            && lhs.origin == rhs.origin
            && lhs.surrogateAuthRequired == rhs.surrogateAuthRequired
    }
}

extension ClientScopeRepresentation: Equatable {
    public static func == (lhs: ClientScopeRepresentation, rhs: ClientScopeRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.description == rhs.description
            && lhs.`protocol` == rhs.`protocol`
            && lhs.attributes == rhs.attributes
            && lhs.protocolMappers == rhs.protocolMappers
    }
}

extension ProtocolMapperRepresentation: Equatable {
    public static func == (lhs: ProtocolMapperRepresentation, rhs: ProtocolMapperRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.`protocol` == rhs.`protocol`
            && lhs.protocolMapper == rhs.protocolMapper
            && lhs.consentRequired == rhs.consentRequired
            && lhs.config == rhs.config
    }
}

extension RolesRepresentation: Equatable {
    public static func == (lhs: RolesRepresentation, rhs: RolesRepresentation) -> Bool {
        lhs.realm == rhs.realm
            && lhs.client == rhs.client
    }
}

extension IdentityProviderRepresentation: Equatable {
    public static func == (lhs: IdentityProviderRepresentation, rhs: IdentityProviderRepresentation) -> Bool {
        lhs.alias == rhs.alias
            && lhs.displayName == rhs.displayName
            && lhs.internalId == rhs.internalId
            && lhs.providerId == rhs.providerId
            && lhs.enabled == rhs.enabled
            && lhs.trustEmail == rhs.trustEmail
            && lhs.storeToken == rhs.storeToken
            && lhs.addReadTokenRoleOnCreate == rhs.addReadTokenRoleOnCreate
            && lhs.authenticateByDefault == rhs.authenticateByDefault
            && lhs.linkOnly == rhs.linkOnly
            && lhs.hideOnLogin == rhs.hideOnLogin
            && lhs.firstBrokerLoginFlowAlias == rhs.firstBrokerLoginFlowAlias
            && lhs.postBrokerLoginFlowAlias == rhs.postBrokerLoginFlowAlias
            && lhs.organizationId == rhs.organizationId
            && lhs.config == rhs.config
    }
}

extension IdentityProviderMapperRepresentation: Equatable {
    public static func == (lhs: IdentityProviderMapperRepresentation, rhs: IdentityProviderMapperRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.identityProviderAlias == rhs.identityProviderAlias
            && lhs.identityProviderMapper == rhs.identityProviderMapper
            && lhs.config == rhs.config
    }
}

extension AuthenticationFlowRepresentation: Equatable {
    public static func == (lhs: AuthenticationFlowRepresentation, rhs: AuthenticationFlowRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.alias == rhs.alias
            && lhs.description == rhs.description
            && lhs.providerId == rhs.providerId
            && lhs.topLevel == rhs.topLevel
            && lhs.builtIn == rhs.builtIn
            && lhs.authenticationExecutions == rhs.authenticationExecutions
    }
}

extension AuthenticationExecutionExportRepresentation: Equatable {
    public static func == (lhs: AuthenticationExecutionExportRepresentation, rhs: AuthenticationExecutionExportRepresentation) -> Bool {
        lhs.authenticatorConfig == rhs.authenticatorConfig
            && lhs.authenticator == rhs.authenticator
            && lhs.authenticatorFlow == rhs.authenticatorFlow
            && lhs.requirement == rhs.requirement
            && lhs.priority == rhs.priority
            && lhs.autheticatorFlow == rhs.autheticatorFlow
            && lhs.flowAlias == rhs.flowAlias
            && lhs.userSetupAllowed == rhs.userSetupAllowed
    }
}

extension RequiredActionProviderRepresentation: Equatable {
    public static func == (lhs: RequiredActionProviderRepresentation, rhs: RequiredActionProviderRepresentation) -> Bool {
        lhs.alias == rhs.alias
            && lhs.name == rhs.name
            && lhs.providerId == rhs.providerId
            && lhs.enabled == rhs.enabled
            && lhs.defaultAction == rhs.defaultAction
            && lhs.priority == rhs.priority
            && lhs.config == rhs.config
    }
}

extension ResourceServerRepresentation: Equatable {
    public static func == (lhs: ResourceServerRepresentation, rhs: ResourceServerRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.clientId == rhs.clientId
            && lhs.name == rhs.name
            && lhs.allowRemoteResourceManagement == rhs.allowRemoteResourceManagement
            && lhs.policyEnforcementMode == rhs.policyEnforcementMode
            && lhs.decisionStrategy == rhs.decisionStrategy
    }
}

// MARK: - Property 9: DTO Round-Trip Serialization (Identity DTOs)

/// **Validates: Requirements 7.6**
///
/// Property 9: DTO Round-Trip Serialization —
/// Encoding identity DTO instances to JSON with `JSONEncoder` and decoding with `JSONDecoder`
/// produces values equivalent to the originals. Tests parameterize across
/// `UserRepresentation`, `GroupRepresentation`, `RoleRepresentation`,
/// `RealmRepresentation`, `ClientRepresentation`, and `ClientScopeRepresentation`.
@Suite("Identity DTO Round-Trip (Property 9)")
struct IdentityDTORoundTripTests {

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - UserRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("UserRepresentation round-trips with all fields populated")
    func userRepresentationFullRoundTrip() throws {
        let original = UserRepresentation(
            id: "user-123",
            username: "jdoe",
            firstName: "John",
            lastName: "Doe",
            email: "jdoe@example.com",
            emailVerified: true,
            enabled: true,
            attributes: ["org": ["engineering", "platform"]],
            createdTimestamp: 1700000000000,
            federationLink: "ldap-provider",
            serviceAccountClientId: "my-service",
            credentials: [
                CredentialRepresentation(id: "cred-1", type: "password", value: "secret", temporary: false)
            ],
            disableableCredentialTypes: ["otp"],
            requiredActions: ["VERIFY_EMAIL"],
            federatedIdentities: [
                FederatedIdentityRepresentation(identityProvider: "google", userId: "goog-123", userName: "john.doe@gmail.com")
            ],
            realmRoles: ["admin", "user"],
            clientRoles: ["my-client": ["manage-users"]],
            clientConsents: [
                UserConsentRepresentation(clientId: "consent-client", grantedClientScopes: ["openid", "profile"], createdDate: 1700000000, lastUpdatedDate: 1700001000)
            ],
            notBefore: 0,
            groups: ["/admins", "/devs"],
            access: ["view": true, "manage": true]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(UserRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("UserRepresentation round-trips with minimal fields (empty instance)")
    func userRepresentationMinimalRoundTrip() throws {
        let original = UserRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(UserRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - GroupRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("GroupRepresentation round-trips with all fields populated")
    func groupRepresentationFullRoundTrip() throws {
        let original = GroupRepresentation(
            id: "group-abc",
            name: "Engineering",
            description: "Engineering team group",
            path: "/engineering",
            parentId: "root-group",
            subGroupCount: 3,
            subGroups: [
                GroupRepresentation(id: "sub-1", name: "Backend", path: "/engineering/backend")
            ],
            attributes: ["department": ["eng"]],
            realmRoles: ["user"],
            clientRoles: ["api-client": ["read"]],
            access: ["view": true, "manage": false]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(GroupRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("GroupRepresentation round-trips with minimal fields (empty instance)")
    func groupRepresentationMinimalRoundTrip() throws {
        let original = GroupRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(GroupRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - RoleRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("RoleRepresentation round-trips with all fields populated")
    func roleRepresentationFullRoundTrip() throws {
        let original = RoleRepresentation(
            id: "role-456",
            name: "admin",
            description: "Administrator role with full access",
            composite: true,
            clientRole: false,
            composites: RoleRepresentation.Composites(
                realm: ["manage-users", "manage-clients"],
                client: ["realm-management": ["manage-realm"]]
            ),
            containerId: "realm-master",
            attributes: ["priority": ["high"]]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(RoleRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("RoleRepresentation round-trips with minimal fields (empty instance)")
    func roleRepresentationMinimalRoundTrip() throws {
        let original = RoleRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(RoleRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - RealmRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("RealmRepresentation round-trips with populated fields")
    func realmRepresentationFullRoundTrip() throws {
        let original = RealmRepresentation(
            id: "realm-id-1",
            realm: "my-realm",
            displayName: "My Realm",
            displayNameHtml: "<h1>My Realm</h1>",
            enabled: true,
            sslRequired: "external",
            registrationAllowed: true,
            registrationEmailAsUsername: false,
            rememberMe: true,
            verifyEmail: true,
            loginWithEmailAllowed: true,
            duplicateEmailsAllowed: false,
            resetPasswordAllowed: true,
            editUsernameAllowed: false,
            bruteForceProtected: true,
            permanentLockout: false,
            maxTemporaryLockouts: 5,
            maxFailureWaitSeconds: 900,
            minimumQuickLoginWaitSeconds: 60,
            waitIncrementSeconds: 60,
            quickLoginCheckMilliSeconds: 1000,
            maxDeltaTimeSeconds: 43200,
            failureFactor: 30,
            notBefore: 0,
            defaultSignatureAlgorithm: "RS256",
            revokeRefreshToken: false,
            refreshTokenMaxReuse: 0,
            ssoSessionIdleTimeout: 1800,
            ssoSessionMaxLifespan: 36000,
            accessTokenLifespan: 300,
            accessCodeLifespan: 60,
            passwordPolicy: "length(8)",
            loginTheme: "keycloak",
            accountTheme: "keycloak",
            adminTheme: "keycloak",
            emailTheme: "keycloak",
            eventsEnabled: true,
            eventsExpiration: 86400,
            eventsListeners: ["jboss-logging"],
            enabledEventTypes: ["LOGIN", "LOGOUT"],
            adminEventsEnabled: true,
            adminEventsDetailsEnabled: true,
            internationalizationEnabled: true,
            supportedLocales: ["en", "de", "fr"],
            defaultLocale: "en",
            userManagedAccessAllowed: false,
            organizationsEnabled: false,
            adminPermissionsEnabled: false,
            roles: RolesRepresentation(
                realm: [RoleRepresentation(id: "r1", name: "user")]
            ),
            groups: [GroupRepresentation(id: "g1", name: "default")],
            defaultRole: RoleRepresentation(id: "default-role", name: "default-roles-my-realm"),
            attributes: ["frontendUrl": "https://keycloak.example.com"],
            browserSecurityHeaders: ["contentSecurityPolicy": "frame-src 'self'"],
            smtpServer: ["host": "smtp.example.com"],
            keycloakVersion: "25.0.0"
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(RealmRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("RealmRepresentation round-trips with minimal fields (empty instance)")
    func realmRepresentationMinimalRoundTrip() throws {
        let original = RealmRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(RealmRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - ClientRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ClientRepresentation round-trips with all fields populated")
    func clientRepresentationFullRoundTrip() throws {
        let original = ClientRepresentation(
            id: "client-uuid-1",
            clientId: "my-app",
            name: "My Application",
            description: "A sample Keycloak client",
            type: "confidential",
            rootUrl: "https://app.example.com",
            adminUrl: "https://app.example.com/admin",
            baseUrl: "/",
            enabled: true,
            alwaysDisplayInConsole: false,
            clientAuthenticatorType: "client-secret",
            secret: "super-secret-value",
            registrationAccessToken: "reg-token-123",
            redirectUris: ["https://app.example.com/callback", "https://app.example.com/silent-refresh"],
            webOrigins: ["https://app.example.com"],
            notBefore: 0,
            bearerOnly: false,
            consentRequired: false,
            standardFlowEnabled: true,
            implicitFlowEnabled: false,
            directAccessGrantsEnabled: true,
            serviceAccountsEnabled: true,
            authorizationServicesEnabled: true,
            publicClient: false,
            frontchannelLogout: true,
            protocol: "openid-connect",
            attributes: ["post.logout.redirect.uris": "https://app.example.com/logout"],
            authenticationFlowBindingOverrides: ["browser": "my-flow-id"],
            fullScopeAllowed: true,
            nodeReRegistrationTimeout: -1,
            registeredNodes: ["node1": 1700000000],
            protocolMappers: [
                ProtocolMapperRepresentation(
                    id: "mapper-1",
                    name: "audience-mapper",
                    protocol: "openid-connect",
                    protocolMapper: "oidc-audience-mapper",
                    consentRequired: false,
                    config: ["included.client.audience": "my-api"]
                )
            ],
            defaultClientScopes: ["openid", "profile", "email"],
            optionalClientScopes: ["address", "phone"],
            authorizationSettings: ResourceServerRepresentation(
                id: "authz-1",
                clientId: "my-app",
                policyEnforcementMode: .enforcing,
                decisionStrategy: .unanimous
            ),
            access: ["view": true, "configure": true, "manage": true],
            origin: "https://keycloak.example.com",
            surrogateAuthRequired: false
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ClientRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ClientRepresentation round-trips with minimal fields (empty instance)")
    func clientRepresentationMinimalRoundTrip() throws {
        let original = ClientRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ClientRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - ClientScopeRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ClientScopeRepresentation round-trips with all fields populated")
    func clientScopeRepresentationFullRoundTrip() throws {
        let original = ClientScopeRepresentation(
            id: "scope-uuid-1",
            name: "email",
            description: "OpenID Connect email scope",
            protocol: "openid-connect",
            attributes: ["include.in.token.scope": "true", "display.on.consent.screen": "true"],
            protocolMappers: [
                ProtocolMapperRepresentation(
                    id: "email-mapper",
                    name: "email",
                    protocol: "openid-connect",
                    protocolMapper: "oidc-usermodel-attribute-mapper",
                    consentRequired: false,
                    config: ["user.attribute": "email", "claim.name": "email"]
                )
            ]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ClientScopeRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ClientScopeRepresentation round-trips with minimal fields (empty instance)")
    func clientScopeRepresentationMinimalRoundTrip() throws {
        let original = ClientScopeRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ClientScopeRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - Parameterized round-trip across all identity DTO types

    /// A type-erased wrapper to allow parameterized testing across different DTO types.
    enum DTOCase: CustomStringConvertible {
        case user(UserRepresentation)
        case group(GroupRepresentation)
        case role(RoleRepresentation)
        case realm(RealmRepresentation)
        case client(ClientRepresentation)
        case clientScope(ClientScopeRepresentation)

        var description: String {
            switch self {
            case .user(let u): return "UserRepresentation(\(u.username ?? "empty"))"
            case .group(let g): return "GroupRepresentation(\(g.name ?? "empty"))"
            case .role(let r): return "RoleRepresentation(\(r.name ?? "empty"))"
            case .realm(let r): return "RealmRepresentation(\(r.realm ?? "empty"))"
            case .client(let c): return "ClientRepresentation(\(c.clientId ?? "empty"))"
            case .clientScope(let cs): return "ClientScopeRepresentation(\(cs.name ?? "empty"))"
            }
        }
    }

    static let allDTOCases: [DTOCase] = [
        // User instances
        .user(UserRepresentation(id: "u1", username: "alice", email: "alice@test.com", enabled: true)),
        .user(UserRepresentation()),
        // Group instances
        .group(GroupRepresentation(id: "g1", name: "admins", path: "/admins", subGroupCount: 2)),
        .group(GroupRepresentation()),
        // Role instances
        .role(RoleRepresentation(id: "r1", name: "manager", composite: true, composites: .init(realm: ["user"]))),
        .role(RoleRepresentation()),
        // Realm instances
        .realm(RealmRepresentation(id: "realm1", realm: "test-realm", enabled: true, sslRequired: "external")),
        .realm(RealmRepresentation()),
        // Client instances
        .client(ClientRepresentation(id: "c1", clientId: "webapp", enabled: true, protocol: "openid-connect")),
        .client(ClientRepresentation()),
        // ClientScope instances
        .clientScope(ClientScopeRepresentation(id: "cs1", name: "profile", protocol: "openid-connect")),
        .clientScope(ClientScopeRepresentation()),
    ]

    /// **Validates: Requirements 7.6**
    ///
    /// Property 9: For all identity DTO instances, encoding to JSON and decoding back
    /// produces an equivalent value.
    @Test("round-trip property holds for all identity DTO types", arguments: allDTOCases)
    func roundTripProperty(dtoCase: DTOCase) throws {
        switch dtoCase {
        case .user(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(UserRepresentation.self, from: data)
            #expect(decoded == original)
        case .group(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(GroupRepresentation.self, from: data)
            #expect(decoded == original)
        case .role(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(RoleRepresentation.self, from: data)
            #expect(decoded == original)
        case .realm(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(RealmRepresentation.self, from: data)
            #expect(decoded == original)
        case .client(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(ClientRepresentation.self, from: data)
            #expect(decoded == original)
        case .clientScope(let original):
            let data = try encoder.encode(original)
            let decoded = try decoder.decode(ClientScopeRepresentation.self, from: data)
            #expect(decoded == original)
        }
    }
}
