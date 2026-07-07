import Foundation

/// Represents a required action provider configuration. Maps to Java's `RequiredActionProviderRepresentation`.
public struct RequiredActionProviderRepresentation: Codable, Sendable {
    public var alias: String?
    public var name: String?
    public var providerId: String?
    public var enabled: Bool?
    public var defaultAction: Bool?
    public var priority: Int?
    public var config: [String: String]?

    public init(
        alias: String? = nil,
        name: String? = nil,
        providerId: String? = nil,
        enabled: Bool? = nil,
        defaultAction: Bool? = nil,
        priority: Int? = nil,
        config: [String: String]? = nil
    ) {
        self.alias = alias
        self.name = name
        self.providerId = providerId
        self.enabled = enabled
        self.defaultAction = defaultAction
        self.priority = priority
        self.config = config
    }
}
