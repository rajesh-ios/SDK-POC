import Foundation

// MARK: - TracerProtocol

public protocol TracerProtocol: Sendable {
    func startSpan(
        _ name: String,
        kind: SpanKind,
        attributes: SpanAttributes,
        parent: SpanContext?
    ) -> Span
}
