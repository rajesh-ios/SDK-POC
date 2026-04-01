import Foundation

// MARK: - SpanStatus

public struct SpanStatus: Hashable, Sendable, Codable {
    public enum Code: String, Sendable, Codable {
        case unset
        case ok
        case error
    }

    public var code: Code
    public var message: String?

    public init(code: Code = .unset, message: String? = nil) {
        self.code = code
        self.message = message
    }
}
