import Foundation

// MARK: - SpanAttributes

public struct SpanAttributes: Hashable, Sendable {
    public private(set) var values: [String: AttributeValue]

    public init(values: [String: AttributeValue] = [:]) {
        self.values = values
    }

    public mutating func set(_ key: String, value: AttributeValue) {
        values[key] = value
    }
}

// MARK: - AttributeValue

public enum AttributeValue: Hashable, Sendable, Codable {
    case string(String)
    case int(Int64)
    case double(Double)
    case bool(Bool)
}
