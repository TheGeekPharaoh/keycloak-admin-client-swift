import Foundation

/// Represents a complete Keycloak realm configuration. Maps to Java's `RealmRepresentation`.
/// This is a large struct with 70+ optional fields covering all realm settings.
public struct RealmRepresentation: Codable, Sendable {
    // MARK: - Basic Info
    public var id: String?
    public var realm: String?
    public var displayName: String?
    public var displayNameHtml: String?
    public var enabled: Bool?
    public var sslRequired: String?

    // MARK: - Registration & Login
    public var registrationAllowed: Bool?
    public var registrationEmailAsUsername: Bool?
    public var rememberMe: Bool?
    public var verifyEmail: Bool?
    public var loginWithEmailAllowed: Bool?
    public var duplicateEmailsAllowed: Bool?
    public var resetPasswordAllowed: Bool?
    public var editUsernameAllowed: Bool?

    // MARK: - Brute Force Detection
    public var bruteForceProtected: Bool?
    public var permanentLockout: Bool?
    public var maxTemporaryLockouts: Int?
    public var maxFailureWaitSeconds: Int?
    public var minimumQuickLoginWaitSeconds: Int?
    public var waitIncrementSeconds: Int?
    public var quickLoginCheckMilliSeconds: Int64?
    public var maxDeltaTimeSeconds: Int?
    public var failureFactor: Int?

    // MARK: - Not Before
    public var notBefore: Int?

    // MARK: - Token Signature & Refresh
    public var defaultSignatureAlgorithm: String?
    public var revokeRefreshToken: Bool?
    public var refreshTokenMaxReuse: Int?

    // MARK: - Session Timespans
    public var ssoSessionIdleTimeout: Int?
    public var ssoSessionMaxLifespan: Int?
    public var ssoSessionIdleTimeoutRememberMe: Int?
    public var ssoSessionMaxLifespanRememberMe: Int?
    public var offlineSessionIdleTimeout: Int?
    public var offlineSessionMaxLifespanEnabled: Bool?
    public var offlineSessionMaxLifespan: Int?
    public var clientSessionIdleTimeout: Int?
    public var clientSessionMaxLifespan: Int?
    public var clientOfflineSessionIdleTimeout: Int?
    public var clientOfflineSessionMaxLifespan: Int?

    // MARK: - Token Timespans
    public var accessTokenLifespan: Int?
    public var accessTokenLifespanForImplicitFlow: Int?
    public var accessCodeLifespan: Int?
    public var accessCodeLifespanUserAction: Int?
    public var accessCodeLifespanLogin: Int?
    public var actionTokenGeneratedByAdminLifespan: Int?
    public var actionTokenGeneratedByUserLifespan: Int?
    public var oauth2DeviceCodeLifespan: Int?
    public var oauth2DevicePollingInterval: Int?

    // MARK: - Password Policy
    public var passwordPolicy: String?

    // MARK: - Themes
    public var loginTheme: String?
    public var accountTheme: String?
    public var adminTheme: String?
    public var emailTheme: String?

    // MARK: - Events
    public var eventsEnabled: Bool?
    public var eventsExpiration: Int64?
    public var eventsListeners: [String]?
    public var enabledEventTypes: [String]?
    public var adminEventsEnabled: Bool?
    public var adminEventsDetailsEnabled: Bool?

    // MARK: - Internationalization
    public var internationalizationEnabled: Bool?
    public var supportedLocales: [String]?
    public var defaultLocale: String?

    // MARK: - Access Controls
    public var userManagedAccessAllowed: Bool?
    public var organizationsEnabled: Bool?
    public var adminPermissionsEnabled: Bool?

    // MARK: - Nested Resources
    public var roles: RolesRepresentation?
    public var groups: [GroupRepresentation]?
    public var defaultRole: RoleRepresentation?
    public var clients: [ClientRepresentation]?
    public var clientScopes: [ClientScopeRepresentation]?
    public var users: [UserRepresentation]?
    public var identityProviders: [IdentityProviderRepresentation]?
    public var identityProviderMappers: [IdentityProviderMapperRepresentation]?
    public var authenticationFlows: [AuthenticationFlowRepresentation]?
    public var requiredActions: [RequiredActionProviderRepresentation]?

    // MARK: - Config Maps
    public var attributes: [String: String]?
    public var browserSecurityHeaders: [String: String]?
    public var smtpServer: [String: String]?

    // MARK: - Metadata
    public var keycloakVersion: String?

    // MARK: - Initializer

    public init(
        id: String? = nil,
        realm: String? = nil,
        displayName: String? = nil,
        displayNameHtml: String? = nil,
        enabled: Bool? = nil,
        sslRequired: String? = nil,
        registrationAllowed: Bool? = nil,
        registrationEmailAsUsername: Bool? = nil,
        rememberMe: Bool? = nil,
        verifyEmail: Bool? = nil,
        loginWithEmailAllowed: Bool? = nil,
        duplicateEmailsAllowed: Bool? = nil,
        resetPasswordAllowed: Bool? = nil,
        editUsernameAllowed: Bool? = nil,
        bruteForceProtected: Bool? = nil,
        permanentLockout: Bool? = nil,
        maxTemporaryLockouts: Int? = nil,
        maxFailureWaitSeconds: Int? = nil,
        minimumQuickLoginWaitSeconds: Int? = nil,
        waitIncrementSeconds: Int? = nil,
        quickLoginCheckMilliSeconds: Int64? = nil,
        maxDeltaTimeSeconds: Int? = nil,
        failureFactor: Int? = nil,
        notBefore: Int? = nil,
        defaultSignatureAlgorithm: String? = nil,
        revokeRefreshToken: Bool? = nil,
        refreshTokenMaxReuse: Int? = nil,
        ssoSessionIdleTimeout: Int? = nil,
        ssoSessionMaxLifespan: Int? = nil,
        ssoSessionIdleTimeoutRememberMe: Int? = nil,
        ssoSessionMaxLifespanRememberMe: Int? = nil,
        offlineSessionIdleTimeout: Int? = nil,
        offlineSessionMaxLifespanEnabled: Bool? = nil,
        offlineSessionMaxLifespan: Int? = nil,
        clientSessionIdleTimeout: Int? = nil,
        clientSessionMaxLifespan: Int? = nil,
        clientOfflineSessionIdleTimeout: Int? = nil,
        clientOfflineSessionMaxLifespan: Int? = nil,
        accessTokenLifespan: Int? = nil,
        accessTokenLifespanForImplicitFlow: Int? = nil,
        accessCodeLifespan: Int? = nil,
        accessCodeLifespanUserAction: Int? = nil,
        accessCodeLifespanLogin: Int? = nil,
        actionTokenGeneratedByAdminLifespan: Int? = nil,
        actionTokenGeneratedByUserLifespan: Int? = nil,
        oauth2DeviceCodeLifespan: Int? = nil,
        oauth2DevicePollingInterval: Int? = nil,
        passwordPolicy: String? = nil,
        loginTheme: String? = nil,
        accountTheme: String? = nil,
        adminTheme: String? = nil,
        emailTheme: String? = nil,
        eventsEnabled: Bool? = nil,
        eventsExpiration: Int64? = nil,
        eventsListeners: [String]? = nil,
        enabledEventTypes: [String]? = nil,
        adminEventsEnabled: Bool? = nil,
        adminEventsDetailsEnabled: Bool? = nil,
        internationalizationEnabled: Bool? = nil,
        supportedLocales: [String]? = nil,
        defaultLocale: String? = nil,
        userManagedAccessAllowed: Bool? = nil,
        organizationsEnabled: Bool? = nil,
        adminPermissionsEnabled: Bool? = nil,
        roles: RolesRepresentation? = nil,
        groups: [GroupRepresentation]? = nil,
        defaultRole: RoleRepresentation? = nil,
        clients: [ClientRepresentation]? = nil,
        clientScopes: [ClientScopeRepresentation]? = nil,
        users: [UserRepresentation]? = nil,
        identityProviders: [IdentityProviderRepresentation]? = nil,
        identityProviderMappers: [IdentityProviderMapperRepresentation]? = nil,
        authenticationFlows: [AuthenticationFlowRepresentation]? = nil,
        requiredActions: [RequiredActionProviderRepresentation]? = nil,
        attributes: [String: String]? = nil,
        browserSecurityHeaders: [String: String]? = nil,
        smtpServer: [String: String]? = nil,
        keycloakVersion: String? = nil
    ) {
        self.id = id
        self.realm = realm
        self.displayName = displayName
        self.displayNameHtml = displayNameHtml
        self.enabled = enabled
        self.sslRequired = sslRequired
        self.registrationAllowed = registrationAllowed
        self.registrationEmailAsUsername = registrationEmailAsUsername
        self.rememberMe = rememberMe
        self.verifyEmail = verifyEmail
        self.loginWithEmailAllowed = loginWithEmailAllowed
        self.duplicateEmailsAllowed = duplicateEmailsAllowed
        self.resetPasswordAllowed = resetPasswordAllowed
        self.editUsernameAllowed = editUsernameAllowed
        self.bruteForceProtected = bruteForceProtected
        self.permanentLockout = permanentLockout
        self.maxTemporaryLockouts = maxTemporaryLockouts
        self.maxFailureWaitSeconds = maxFailureWaitSeconds
        self.minimumQuickLoginWaitSeconds = minimumQuickLoginWaitSeconds
        self.waitIncrementSeconds = waitIncrementSeconds
        self.quickLoginCheckMilliSeconds = quickLoginCheckMilliSeconds
        self.maxDeltaTimeSeconds = maxDeltaTimeSeconds
        self.failureFactor = failureFactor
        self.notBefore = notBefore
        self.defaultSignatureAlgorithm = defaultSignatureAlgorithm
        self.revokeRefreshToken = revokeRefreshToken
        self.refreshTokenMaxReuse = refreshTokenMaxReuse
        self.ssoSessionIdleTimeout = ssoSessionIdleTimeout
        self.ssoSessionMaxLifespan = ssoSessionMaxLifespan
        self.ssoSessionIdleTimeoutRememberMe = ssoSessionIdleTimeoutRememberMe
        self.ssoSessionMaxLifespanRememberMe = ssoSessionMaxLifespanRememberMe
        self.offlineSessionIdleTimeout = offlineSessionIdleTimeout
        self.offlineSessionMaxLifespanEnabled = offlineSessionMaxLifespanEnabled
        self.offlineSessionMaxLifespan = offlineSessionMaxLifespan
        self.clientSessionIdleTimeout = clientSessionIdleTimeout
        self.clientSessionMaxLifespan = clientSessionMaxLifespan
        self.clientOfflineSessionIdleTimeout = clientOfflineSessionIdleTimeout
        self.clientOfflineSessionMaxLifespan = clientOfflineSessionMaxLifespan
        self.accessTokenLifespan = accessTokenLifespan
        self.accessTokenLifespanForImplicitFlow = accessTokenLifespanForImplicitFlow
        self.accessCodeLifespan = accessCodeLifespan
        self.accessCodeLifespanUserAction = accessCodeLifespanUserAction
        self.accessCodeLifespanLogin = accessCodeLifespanLogin
        self.actionTokenGeneratedByAdminLifespan = actionTokenGeneratedByAdminLifespan
        self.actionTokenGeneratedByUserLifespan = actionTokenGeneratedByUserLifespan
        self.oauth2DeviceCodeLifespan = oauth2DeviceCodeLifespan
        self.oauth2DevicePollingInterval = oauth2DevicePollingInterval
        self.passwordPolicy = passwordPolicy
        self.loginTheme = loginTheme
        self.accountTheme = accountTheme
        self.adminTheme = adminTheme
        self.emailTheme = emailTheme
        self.eventsEnabled = eventsEnabled
        self.eventsExpiration = eventsExpiration
        self.eventsListeners = eventsListeners
        self.enabledEventTypes = enabledEventTypes
        self.adminEventsEnabled = adminEventsEnabled
        self.adminEventsDetailsEnabled = adminEventsDetailsEnabled
        self.internationalizationEnabled = internationalizationEnabled
        self.supportedLocales = supportedLocales
        self.defaultLocale = defaultLocale
        self.userManagedAccessAllowed = userManagedAccessAllowed
        self.organizationsEnabled = organizationsEnabled
        self.adminPermissionsEnabled = adminPermissionsEnabled
        self.roles = roles
        self.groups = groups
        self.defaultRole = defaultRole
        self.clients = clients
        self.clientScopes = clientScopes
        self.users = users
        self.identityProviders = identityProviders
        self.identityProviderMappers = identityProviderMappers
        self.authenticationFlows = authenticationFlows
        self.requiredActions = requiredActions
        self.attributes = attributes
        self.browserSecurityHeaders = browserSecurityHeaders
        self.smtpServer = smtpServer
        self.keycloakVersion = keycloakVersion
    }
}
