import Foundation

/// Represents a validation or processing error returned by the Keycloak server.
/// Maps to Java's `ErrorRepresentation`. Contains a recursive `errors` field
/// for nested error details.
public struct ErrorRepresentation: Codable, Sendable {
    public var field: String?
    public var message: String?
    public var params: [String]?
    public var errors: [ErrorRepresentation]?

    public init(
        field: String? = nil,
        message: String? = nil,
        params: [String]? = nil,
        errors: [ErrorRepresentation]? = nil
    ) {
        self.field = field
        self.message = message
        self.params = params
        self.errors = errors
    }
}
