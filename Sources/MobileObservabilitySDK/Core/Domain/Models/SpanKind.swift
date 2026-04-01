import Foundation

// MARK: - SpanKind

public enum SpanKind: String, Sendable, Codable {
    case unspecified = "SPAN_KIND_UNSPECIFIED"
    case `internal` = "SPAN_KIND_INTERNAL"
    case server = "SPAN_KIND_SERVER"
    case client = "SPAN_KIND_CLIENT"
    case producer = "SPAN_KIND_PRODUCER"
    case consumer = "SPAN_KIND_CONSUMER"
}
