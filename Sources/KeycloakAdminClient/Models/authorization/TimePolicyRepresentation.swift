import Foundation

/// Time-based policy representation with time-bound fields.
/// Maps to Java's `TimePolicyRepresentation`.
public struct TimePolicyRepresentation: Codable, Sendable {
    // Base fields from PolicyRepresentation
    public var id: String?
    public var name: String?
    public var description: String?
    public var type: String?
    public var policies: [String]?
    public var resources: [String]?
    public var scopes: [String]?
    public var logic: Logic?
    public var decisionStrategy: DecisionStrategy?
    public var owner: String?
    public var config: [String: String]?

    // Subtype-specific fields
    public var notBefore: String?
    public var notOnOrAfter: String?
    public var dayMonth: String?
    public var dayMonthEnd: String?
    public var month: String?
    public var monthEnd: String?
    public var year: String?
    public var yearEnd: String?
    public var hour: String?
    public var hourEnd: String?
    public var minute: String?
    public var minuteEnd: String?

    public init(
        id: String? = nil,
        name: String? = nil,
        description: String? = nil,
        type: String? = nil,
        policies: [String]? = nil,
        resources: [String]? = nil,
        scopes: [String]? = nil,
        logic: Logic? = nil,
        decisionStrategy: DecisionStrategy? = nil,
        owner: String? = nil,
        config: [String: String]? = nil,
        notBefore: String? = nil,
        notOnOrAfter: String? = nil,
        dayMonth: String? = nil,
        dayMonthEnd: String? = nil,
        month: String? = nil,
        monthEnd: String? = nil,
        year: String? = nil,
        yearEnd: String? = nil,
        hour: String? = nil,
        hourEnd: String? = nil,
        minute: String? = nil,
        minuteEnd: String? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.policies = policies
        self.resources = resources
        self.scopes = scopes
        self.logic = logic
        self.decisionStrategy = decisionStrategy
        self.owner = owner
        self.config = config
        self.notBefore = notBefore
        self.notOnOrAfter = notOnOrAfter
        self.dayMonth = dayMonth
        self.dayMonthEnd = dayMonthEnd
        self.month = month
        self.monthEnd = monthEnd
        self.year = year
        self.yearEnd = yearEnd
        self.hour = hour
        self.hourEnd = hourEnd
        self.minute = minute
        self.minuteEnd = minuteEnd
    }
}
