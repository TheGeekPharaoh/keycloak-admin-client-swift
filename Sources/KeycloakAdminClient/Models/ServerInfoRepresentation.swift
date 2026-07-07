import Foundation

/// Represents Keycloak server information. Maps to Java's `ServerInfoRepresentation`.
public struct ServerInfoRepresentation: Codable, Sendable {
    public var systemInfo: SystemInfoRepresentation?
    public var memoryInfo: MemoryInfoRepresentation?
    public var profileInfo: ProfileInfoRepresentation?
    public var features: [FeatureRepresentation]?
    public var themes: [String: [ThemeInfoRepresentation]]?
    public var socialProviders: [[String: String]]?
    public var identityProviders: [[String: String]]?
    public var clientImporters: [[String: String]]?
    public var providers: [String: SpiInfoRepresentation]?
    public var protocolMapperTypes: [String: [ProtocolMapperTypeRepresentation]]?
    public var builtinProtocolMappers: [String: [ProtocolMapperRepresentation]]?
    public var clientInstallations: [String: [ClientInstallationRepresentation]]?
    public var enums: [String: [String]]?

    public init(
        systemInfo: SystemInfoRepresentation? = nil,
        memoryInfo: MemoryInfoRepresentation? = nil,
        profileInfo: ProfileInfoRepresentation? = nil,
        features: [FeatureRepresentation]? = nil,
        themes: [String: [ThemeInfoRepresentation]]? = nil,
        socialProviders: [[String: String]]? = nil,
        identityProviders: [[String: String]]? = nil,
        clientImporters: [[String: String]]? = nil,
        providers: [String: SpiInfoRepresentation]? = nil,
        protocolMapperTypes: [String: [ProtocolMapperTypeRepresentation]]? = nil,
        builtinProtocolMappers: [String: [ProtocolMapperRepresentation]]? = nil,
        clientInstallations: [String: [ClientInstallationRepresentation]]? = nil,
        enums: [String: [String]]? = nil
    ) {
        self.systemInfo = systemInfo
        self.memoryInfo = memoryInfo
        self.profileInfo = profileInfo
        self.features = features
        self.themes = themes
        self.socialProviders = socialProviders
        self.identityProviders = identityProviders
        self.clientImporters = clientImporters
        self.providers = providers
        self.protocolMapperTypes = protocolMapperTypes
        self.builtinProtocolMappers = builtinProtocolMappers
        self.clientInstallations = clientInstallations
        self.enums = enums
    }
}

/// Represents system information from the Keycloak server. Maps to Java's `SystemInfoRepresentation`.
public struct SystemInfoRepresentation: Codable, Sendable {
    public var version: String?
    public var serverTime: String?
    public var uptime: String?
    public var uptimeMillis: Int64?
    public var javaVersion: String?
    public var javaVendor: String?
    public var javaVm: String?
    public var javaVmVersion: String?
    public var javaRuntime: String?
    public var javaHome: String?
    public var osName: String?
    public var osArchitecture: String?
    public var osVersion: String?
    public var fileEncoding: String?
    public var userName: String?
    public var userDir: String?
    public var userTimezone: String?
    public var userLocale: String?

    public init(
        version: String? = nil,
        serverTime: String? = nil,
        uptime: String? = nil,
        uptimeMillis: Int64? = nil,
        javaVersion: String? = nil,
        javaVendor: String? = nil,
        javaVm: String? = nil,
        javaVmVersion: String? = nil,
        javaRuntime: String? = nil,
        javaHome: String? = nil,
        osName: String? = nil,
        osArchitecture: String? = nil,
        osVersion: String? = nil,
        fileEncoding: String? = nil,
        userName: String? = nil,
        userDir: String? = nil,
        userTimezone: String? = nil,
        userLocale: String? = nil
    ) {
        self.version = version
        self.serverTime = serverTime
        self.uptime = uptime
        self.uptimeMillis = uptimeMillis
        self.javaVersion = javaVersion
        self.javaVendor = javaVendor
        self.javaVm = javaVm
        self.javaVmVersion = javaVmVersion
        self.javaRuntime = javaRuntime
        self.javaHome = javaHome
        self.osName = osName
        self.osArchitecture = osArchitecture
        self.osVersion = osVersion
        self.fileEncoding = fileEncoding
        self.userName = userName
        self.userDir = userDir
        self.userTimezone = userTimezone
        self.userLocale = userLocale
    }
}

/// Represents memory information from the Keycloak server. Maps to Java's `MemoryInfoRepresentation`.
public struct MemoryInfoRepresentation: Codable, Sendable {
    public var total: Int64?
    public var totalFormated: String?
    public var used: Int64?
    public var usedFormated: String?
    public var free: Int64?
    public var freePercentage: Int64?
    public var freeFormated: String?

    public init(
        total: Int64? = nil,
        totalFormated: String? = nil,
        used: Int64? = nil,
        usedFormated: String? = nil,
        free: Int64? = nil,
        freePercentage: Int64? = nil,
        freeFormated: String? = nil
    ) {
        self.total = total
        self.totalFormated = totalFormated
        self.used = used
        self.usedFormated = usedFormated
        self.free = free
        self.freePercentage = freePercentage
        self.freeFormated = freeFormated
    }
}

/// Represents profile information from the Keycloak server. Maps to Java's `ProfileInfoRepresentation`.
public struct ProfileInfoRepresentation: Codable, Sendable {
    public var name: String?
    public var disabledFeatures: [String]?
    public var previewFeatures: [String]?
    public var experimentalFeatures: [String]?

    public init(
        name: String? = nil,
        disabledFeatures: [String]? = nil,
        previewFeatures: [String]? = nil,
        experimentalFeatures: [String]? = nil
    ) {
        self.name = name
        self.disabledFeatures = disabledFeatures
        self.previewFeatures = previewFeatures
        self.experimentalFeatures = experimentalFeatures
    }
}

/// Represents a Keycloak feature. Maps to Java's `FeatureRepresentation`.
public struct FeatureRepresentation: Codable, Sendable {
    public var name: String?
    public var label: String?
    public var type: String?
    public var enabled: Bool?
    public var deprecated: Bool?
    public var dependencies: [String]?

    public init(
        name: String? = nil,
        label: String? = nil,
        type: String? = nil,
        enabled: Bool? = nil,
        deprecated: Bool? = nil,
        dependencies: [String]? = nil
    ) {
        self.name = name
        self.label = label
        self.type = type
        self.enabled = enabled
        self.deprecated = deprecated
        self.dependencies = dependencies
    }
}

/// Represents theme information from the Keycloak server. Maps to Java's `ThemeInfoRepresentation`.
public struct ThemeInfoRepresentation: Codable, Sendable {
    public var name: String?
    public var locales: [String]?

    public init(
        name: String? = nil,
        locales: [String]? = nil
    ) {
        self.name = name
        self.locales = locales
    }
}

/// Represents SPI (Service Provider Interface) information. Maps to Java's `SpiInfoRepresentation`.
/// Note: The `internal` field uses backticks in Swift since it is a reserved keyword.
public struct SpiInfoRepresentation: Codable, Sendable {
    public var `internal`: Bool?
    public var providers: [String: ProviderRepresentation]?

    public init(
        internal: Bool? = nil,
        providers: [String: ProviderRepresentation]? = nil
    ) {
        self.`internal` = `internal`
        self.providers = providers
    }
}

/// Represents a provider within an SPI. Maps to Java's `ProviderRepresentation`.
public struct ProviderRepresentation: Codable, Sendable {
    public var order: Int?
    public var operationalInfo: [String: String]?

    public init(
        order: Int? = nil,
        operationalInfo: [String: String]? = nil
    ) {
        self.order = order
        self.operationalInfo = operationalInfo
    }
}

/// Represents a protocol mapper type. Maps to Java's `ProtocolMapperTypeRepresentation`.
public struct ProtocolMapperTypeRepresentation: Codable, Sendable {
    public var id: String?
    public var name: String?
    public var category: String?
    public var helpText: String?
    public var priority: Int?
    public var properties: [ConfigPropertyRepresentation]?

    public init(
        id: String? = nil,
        name: String? = nil,
        category: String? = nil,
        helpText: String? = nil,
        priority: Int? = nil,
        properties: [ConfigPropertyRepresentation]? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.helpText = helpText
        self.priority = priority
        self.properties = properties
    }
}

/// Represents a configuration property for protocol mappers and components.
/// Maps to Java's `ConfigPropertyRepresentation`.
public struct ConfigPropertyRepresentation: Codable, Sendable {
    public var name: String?
    public var label: String?
    public var helpText: String?
    public var type: String?
    public var defaultValue: String?
    public var options: [String]?
    public var secret: Bool?
    public var required: Bool?
    public var readOnly: Bool?

    public init(
        name: String? = nil,
        label: String? = nil,
        helpText: String? = nil,
        type: String? = nil,
        defaultValue: String? = nil,
        options: [String]? = nil,
        secret: Bool? = nil,
        required: Bool? = nil,
        readOnly: Bool? = nil
    ) {
        self.name = name
        self.label = label
        self.helpText = helpText
        self.type = type
        self.defaultValue = defaultValue
        self.options = options
        self.secret = secret
        self.required = required
        self.readOnly = readOnly
    }
}

/// Represents a client installation option. Maps to Java's `ClientInstallationRepresentation`.
public struct ClientInstallationRepresentation: Codable, Sendable {
    public var id: String?
    public var `protocol`: String?
    public var downloadOnly: Bool?
    public var displayType: String?
    public var helpText: String?
    public var filename: String?
    public var mediaType: String?

    public init(
        id: String? = nil,
        protocol: String? = nil,
        downloadOnly: Bool? = nil,
        displayType: String? = nil,
        helpText: String? = nil,
        filename: String? = nil,
        mediaType: String? = nil
    ) {
        self.id = id
        self.`protocol` = `protocol`
        self.downloadOnly = downloadOnly
        self.displayType = displayType
        self.helpText = helpText
        self.filename = filename
        self.mediaType = mediaType
    }
}
