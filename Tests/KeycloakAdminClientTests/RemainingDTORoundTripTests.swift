import Foundation
import Testing
@testable import KeycloakAdminClient

// MARK: - Equatable conformances for test assertions

extension OrganizationRepresentation: Equatable {
    public static func == (lhs: OrganizationRepresentation, rhs: OrganizationRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.alias == rhs.alias
            && lhs.enabled == rhs.enabled
            && lhs.description == rhs.description
            && lhs.redirectUrl == rhs.redirectUrl
            && lhs.attributes == rhs.attributes
            && lhs.domains == rhs.domains
            && lhs.members == rhs.members
            && lhs.identityProviders == rhs.identityProviders
    }
}

extension OrganizationDomainRepresentation: Equatable {
    public static func == (lhs: OrganizationDomainRepresentation, rhs: OrganizationDomainRepresentation) -> Bool {
        lhs.name == rhs.name
            && lhs.verified == rhs.verified
    }
}

extension MemberRepresentation: Equatable {
    public static func == (lhs: MemberRepresentation, rhs: MemberRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.username == rhs.username
            && lhs.firstName == rhs.firstName
            && lhs.lastName == rhs.lastName
            && lhs.email == rhs.email
            && lhs.emailVerified == rhs.emailVerified
            && lhs.enabled == rhs.enabled
            && lhs.attributes == rhs.attributes
            && lhs.membershipType == rhs.membershipType
    }
}

extension EventRepresentation: Equatable {
    public static func == (lhs: EventRepresentation, rhs: EventRepresentation) -> Bool {
        lhs.time == rhs.time
            && lhs.type == rhs.type
            && lhs.realmId == rhs.realmId
            && lhs.clientId == rhs.clientId
            && lhs.userId == rhs.userId
            && lhs.sessionId == rhs.sessionId
            && lhs.ipAddress == rhs.ipAddress
            && lhs.error == rhs.error
            && lhs.details == rhs.details
    }
}

extension AdminEventRepresentation: Equatable {
    public static func == (lhs: AdminEventRepresentation, rhs: AdminEventRepresentation) -> Bool {
        lhs.time == rhs.time
            && lhs.realmId == rhs.realmId
            && lhs.authDetails == rhs.authDetails
            && lhs.operationType == rhs.operationType
            && lhs.resourceType == rhs.resourceType
            && lhs.resourcePath == rhs.resourcePath
            && lhs.representation == rhs.representation
            && lhs.error == rhs.error
    }
}

extension AuthDetailsRepresentation: Equatable {
    public static func == (lhs: AuthDetailsRepresentation, rhs: AuthDetailsRepresentation) -> Bool {
        lhs.realmId == rhs.realmId
            && lhs.clientId == rhs.clientId
            && lhs.userId == rhs.userId
            && lhs.ipAddress == rhs.ipAddress
    }
}

extension PartialImportRepresentation: Equatable {
    public static func == (lhs: PartialImportRepresentation, rhs: PartialImportRepresentation) -> Bool {
        lhs.policy == rhs.policy
            && lhs.ifResourceExists == rhs.ifResourceExists
            && lhs.users == rhs.users
            && lhs.groups == rhs.groups
            && lhs.clients == rhs.clients
            && lhs.identityProviders == rhs.identityProviders
            && lhs.identityProviderMappers == rhs.identityProviderMappers
            && lhs.roles == rhs.roles
    }
}

extension ServerInfoRepresentation: Equatable {
    public static func == (lhs: ServerInfoRepresentation, rhs: ServerInfoRepresentation) -> Bool {
        lhs.systemInfo == rhs.systemInfo
            && lhs.memoryInfo == rhs.memoryInfo
            && lhs.profileInfo == rhs.profileInfo
            && lhs.features == rhs.features
            && lhs.themes == rhs.themes
            && lhs.socialProviders == rhs.socialProviders
            && lhs.identityProviders == rhs.identityProviders
            && lhs.clientImporters == rhs.clientImporters
            && lhs.providers == rhs.providers
            && lhs.protocolMapperTypes == rhs.protocolMapperTypes
            && lhs.builtinProtocolMappers == rhs.builtinProtocolMappers
            && lhs.clientInstallations == rhs.clientInstallations
            && lhs.enums == rhs.enums
    }
}

extension SystemInfoRepresentation: Equatable {
    public static func == (lhs: SystemInfoRepresentation, rhs: SystemInfoRepresentation) -> Bool {
        lhs.version == rhs.version
            && lhs.serverTime == rhs.serverTime
            && lhs.uptime == rhs.uptime
            && lhs.uptimeMillis == rhs.uptimeMillis
            && lhs.javaVersion == rhs.javaVersion
            && lhs.javaVendor == rhs.javaVendor
            && lhs.javaVm == rhs.javaVm
            && lhs.javaVmVersion == rhs.javaVmVersion
            && lhs.javaRuntime == rhs.javaRuntime
            && lhs.javaHome == rhs.javaHome
            && lhs.osName == rhs.osName
            && lhs.osArchitecture == rhs.osArchitecture
            && lhs.osVersion == rhs.osVersion
            && lhs.fileEncoding == rhs.fileEncoding
            && lhs.userName == rhs.userName
            && lhs.userDir == rhs.userDir
            && lhs.userTimezone == rhs.userTimezone
            && lhs.userLocale == rhs.userLocale
    }
}

extension MemoryInfoRepresentation: Equatable {
    public static func == (lhs: MemoryInfoRepresentation, rhs: MemoryInfoRepresentation) -> Bool {
        lhs.total == rhs.total
            && lhs.totalFormated == rhs.totalFormated
            && lhs.used == rhs.used
            && lhs.usedFormated == rhs.usedFormated
            && lhs.free == rhs.free
            && lhs.freePercentage == rhs.freePercentage
            && lhs.freeFormated == rhs.freeFormated
    }
}

extension ProfileInfoRepresentation: Equatable {
    public static func == (lhs: ProfileInfoRepresentation, rhs: ProfileInfoRepresentation) -> Bool {
        lhs.name == rhs.name
            && lhs.disabledFeatures == rhs.disabledFeatures
            && lhs.previewFeatures == rhs.previewFeatures
            && lhs.experimentalFeatures == rhs.experimentalFeatures
    }
}

extension FeatureRepresentation: Equatable {
    public static func == (lhs: FeatureRepresentation, rhs: FeatureRepresentation) -> Bool {
        lhs.name == rhs.name
            && lhs.label == rhs.label
            && lhs.type == rhs.type
            && lhs.enabled == rhs.enabled
            && lhs.deprecated == rhs.deprecated
            && lhs.dependencies == rhs.dependencies
    }
}

extension ThemeInfoRepresentation: Equatable {
    public static func == (lhs: ThemeInfoRepresentation, rhs: ThemeInfoRepresentation) -> Bool {
        lhs.name == rhs.name
            && lhs.locales == rhs.locales
    }
}

extension SpiInfoRepresentation: Equatable {
    public static func == (lhs: SpiInfoRepresentation, rhs: SpiInfoRepresentation) -> Bool {
        lhs.`internal` == rhs.`internal`
            && lhs.providers == rhs.providers
    }
}

extension ProviderRepresentation: Equatable {
    public static func == (lhs: ProviderRepresentation, rhs: ProviderRepresentation) -> Bool {
        lhs.order == rhs.order
            && lhs.operationalInfo == rhs.operationalInfo
    }
}

extension ProtocolMapperTypeRepresentation: Equatable {
    public static func == (lhs: ProtocolMapperTypeRepresentation, rhs: ProtocolMapperTypeRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.name == rhs.name
            && lhs.category == rhs.category
            && lhs.helpText == rhs.helpText
            && lhs.priority == rhs.priority
            && lhs.properties == rhs.properties
    }
}

extension ConfigPropertyRepresentation: Equatable {
    public static func == (lhs: ConfigPropertyRepresentation, rhs: ConfigPropertyRepresentation) -> Bool {
        lhs.name == rhs.name
            && lhs.label == rhs.label
            && lhs.helpText == rhs.helpText
            && lhs.type == rhs.type
            && lhs.defaultValue == rhs.defaultValue
            && lhs.options == rhs.options
            && lhs.secret == rhs.secret
            && lhs.required == rhs.required
            && lhs.readOnly == rhs.readOnly
    }
}

extension ClientInstallationRepresentation: Equatable {
    public static func == (lhs: ClientInstallationRepresentation, rhs: ClientInstallationRepresentation) -> Bool {
        lhs.id == rhs.id
            && lhs.`protocol` == rhs.`protocol`
            && lhs.downloadOnly == rhs.downloadOnly
            && lhs.displayType == rhs.displayType
            && lhs.helpText == rhs.helpText
            && lhs.filename == rhs.filename
            && lhs.mediaType == rhs.mediaType
    }
}

// MARK: - Property 9: DTO Round-Trip Serialization (Remaining DTOs)

/// **Validates: Requirements 7.6**
///
/// Property 9: DTO Round-Trip Serialization —
/// Encoding remaining DTO instances to JSON with `JSONEncoder` and decoding with `JSONDecoder`
/// produces values equivalent to the originals. Tests cover
/// `OrganizationRepresentation`, `EventRepresentation`, `AdminEventRepresentation`,
/// `PartialImportRepresentation`, and `ServerInfoRepresentation`.
@Suite("Remaining DTO Round-Trip (Property 9)")
struct RemainingDTORoundTripTests {

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    // MARK: - OrganizationRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("OrganizationRepresentation round-trips with all fields populated")
    func organizationRepresentationFullRoundTrip() throws {
        let original = OrganizationRepresentation(
            id: "org-uuid-1",
            name: "Acme Corp",
            alias: "acme",
            enabled: true,
            description: "Primary organization",
            redirectUrl: "https://acme.example.com",
            attributes: ["tier": ["enterprise", "premium"]],
            domains: [
                OrganizationDomainRepresentation(name: "acme.com", verified: true),
                OrganizationDomainRepresentation(name: "acme.org", verified: false)
            ],
            members: [
                MemberRepresentation(
                    id: "member-1",
                    username: "alice",
                    firstName: "Alice",
                    lastName: "Smith",
                    email: "alice@acme.com",
                    emailVerified: true,
                    enabled: true,
                    attributes: ["department": ["engineering"]],
                    membershipType: "MANAGED"
                )
            ],
            identityProviders: [
                IdentityProviderRepresentation(
                    alias: "google",
                    displayName: "Google",
                    providerId: "google",
                    enabled: true
                )
            ]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(OrganizationRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("OrganizationRepresentation round-trips with minimal fields (empty instance)")
    func organizationRepresentationMinimalRoundTrip() throws {
        let original = OrganizationRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(OrganizationRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - EventRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("EventRepresentation round-trips with all fields populated")
    func eventRepresentationFullRoundTrip() throws {
        let original = EventRepresentation(
            time: 1700000000000,
            type: "LOGIN",
            realmId: "realm-abc",
            clientId: "my-client",
            userId: "user-123",
            sessionId: "session-xyz",
            ipAddress: "192.168.1.100",
            error: nil,
            details: ["username": "jdoe", "auth_method": "password"]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(EventRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("EventRepresentation round-trips with minimal fields (empty instance)")
    func eventRepresentationMinimalRoundTrip() throws {
        let original = EventRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(EventRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - AdminEventRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("AdminEventRepresentation round-trips with all fields populated")
    func adminEventRepresentationFullRoundTrip() throws {
        let original = AdminEventRepresentation(
            time: 1700001000000,
            realmId: "realm-abc",
            authDetails: AuthDetailsRepresentation(
                realmId: "master",
                clientId: "admin-cli",
                userId: "admin-user-id",
                ipAddress: "10.0.0.1"
            ),
            operationType: "CREATE",
            resourceType: "USER",
            resourcePath: "users/user-123",
            representation: "{\"username\":\"newuser\"}",
            error: nil
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(AdminEventRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("AdminEventRepresentation round-trips with minimal fields (empty instance)")
    func adminEventRepresentationMinimalRoundTrip() throws {
        let original = AdminEventRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(AdminEventRepresentation.self, from: data)
        #expect(decoded == original)
    }

    // MARK: - PartialImportRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("PartialImportRepresentation round-trips with all fields populated")
    func partialImportRepresentationFullRoundTrip() throws {
        let original = PartialImportRepresentation(
            policy: .overwrite,
            ifResourceExists: "OVERWRITE",
            users: [UserRepresentation(id: "u1", username: "importuser")],
            groups: [GroupRepresentation(id: "g1", name: "imported-group")],
            clients: [ClientRepresentation(id: "c1", clientId: "imported-client")],
            identityProviders: [IdentityProviderRepresentation(alias: "saml-idp", providerId: "saml")],
            identityProviderMappers: [IdentityProviderMapperRepresentation(id: "mapper-1", name: "email-mapper")],
            roles: RolesRepresentation(realm: [RoleRepresentation(id: "r1", name: "imported-role")])
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(PartialImportRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("PartialImportRepresentation round-trips with minimal fields (empty instance)")
    func partialImportRepresentationMinimalRoundTrip() throws {
        let original = PartialImportRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(PartialImportRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6, 7.7**
    @Test("PartialImportRepresentation.Policy enum encodes as uppercase strings",
          arguments: [
            (PartialImportRepresentation.Policy.skip, "SKIP"),
            (PartialImportRepresentation.Policy.overwrite, "OVERWRITE"),
            (PartialImportRepresentation.Policy.fail, "FAIL")
          ])
    func policyEncodesAsUppercase(policy: PartialImportRepresentation.Policy, expectedRawValue: String) throws {
        // Verify raw value is uppercase
        #expect(policy.rawValue == expectedRawValue)

        // Verify JSON encoding produces the uppercase string
        let wrapper = PartialImportRepresentation(policy: policy)
        let data = try encoder.encode(wrapper)
        let jsonString = String(data: data, encoding: .utf8)!
        #expect(jsonString.contains("\"\(expectedRawValue)\""))

        // Verify round-trip through JSON
        let decoded = try decoder.decode(PartialImportRepresentation.self, from: data)
        #expect(decoded.policy == policy)
    }

    // MARK: - ServerInfoRepresentation Round-Trip

    /// **Validates: Requirements 7.6**
    @Test("ServerInfoRepresentation round-trips with all fields populated")
    func serverInfoRepresentationFullRoundTrip() throws {
        let original = ServerInfoRepresentation(
            systemInfo: SystemInfoRepresentation(
                version: "25.0.0",
                serverTime: "2024-01-15T10:30:00Z",
                uptime: "2 days 5 hours",
                uptimeMillis: 190800000,
                javaVersion: "17.0.9",
                javaVendor: "Eclipse Adoptium",
                javaVm: "OpenJDK 64-Bit Server VM",
                javaVmVersion: "17.0.9+9",
                javaRuntime: "OpenJDK Runtime Environment",
                javaHome: "/usr/lib/jvm/java-17",
                osName: "Linux",
                osArchitecture: "amd64",
                osVersion: "6.1.0",
                fileEncoding: "UTF-8",
                userName: "keycloak",
                userDir: "/opt/keycloak",
                userTimezone: "UTC",
                userLocale: "en_US"
            ),
            memoryInfo: MemoryInfoRepresentation(
                total: 536870912,
                totalFormated: "512 MB",
                used: 268435456,
                usedFormated: "256 MB",
                free: 268435456,
                freePercentage: 50,
                freeFormated: "256 MB"
            ),
            profileInfo: ProfileInfoRepresentation(
                name: "community",
                disabledFeatures: ["DOCKER"],
                previewFeatures: ["DECLARATIVE_UI"],
                experimentalFeatures: ["TOKEN_EXCHANGE"]
            ),
            features: [
                FeatureRepresentation(
                    name: "ORGANIZATION",
                    label: "Organization",
                    type: "DEFAULT",
                    enabled: true,
                    deprecated: false,
                    dependencies: ["ADMIN_API"]
                )
            ],
            themes: [
                "login": [ThemeInfoRepresentation(name: "keycloak", locales: ["en", "de"])],
                "account": [ThemeInfoRepresentation(name: "keycloak.v3", locales: ["en"])]
            ],
            socialProviders: [["id": "google", "name": "Google"]],
            identityProviders: [["id": "saml", "name": "SAML v2.0"]],
            clientImporters: [["id": "saml2-entity-descriptor", "name": "SAML v2.0 Entity Descriptor"]],
            providers: [
                "realm": SpiInfoRepresentation(
                    internal: true,
                    providers: ["default": ProviderRepresentation(order: 0, operationalInfo: ["status": "active"])]
                )
            ],
            protocolMapperTypes: [
                "openid-connect": [
                    ProtocolMapperTypeRepresentation(
                        id: "oidc-usermodel-attribute-mapper",
                        name: "User Attribute",
                        category: "Token mapper",
                        helpText: "Map a user attribute to a token claim",
                        priority: 0,
                        properties: [
                            ConfigPropertyRepresentation(
                                name: "user.attribute",
                                label: "User Attribute",
                                helpText: "Name of the user attribute",
                                type: "String",
                                secret: false,
                                required: true
                            )
                        ]
                    )
                ]
            ],
            builtinProtocolMappers: [
                "openid-connect": [
                    ProtocolMapperRepresentation(
                        id: "builtin-mapper-1",
                        name: "email",
                        protocol: "openid-connect",
                        protocolMapper: "oidc-usermodel-attribute-mapper"
                    )
                ]
            ],
            clientInstallations: [
                "openid-connect": [
                    ClientInstallationRepresentation(
                        id: "keycloak-oidc-keycloak-json",
                        protocol: "openid-connect",
                        downloadOnly: false,
                        displayType: "Keycloak OIDC JSON",
                        helpText: "Keycloak adapter config",
                        filename: "keycloak.json",
                        mediaType: "application/json"
                    )
                ]
            ],
            enums: ["operationType": ["CREATE", "UPDATE", "DELETE"]]
        )

        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ServerInfoRepresentation.self, from: data)
        #expect(decoded == original)
    }

    /// **Validates: Requirements 7.6**
    @Test("ServerInfoRepresentation round-trips with minimal fields (empty instance)")
    func serverInfoRepresentationMinimalRoundTrip() throws {
        let original = ServerInfoRepresentation()
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(ServerInfoRepresentation.self, from: data)
        #expect(decoded == original)
    }
}
