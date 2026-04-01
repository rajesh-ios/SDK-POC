import Foundation

// MARK: - SpanExporter

/// Pluggable export sink; map OTLP/HTTP in a dedicated implementation.
public protocol SpanExporter: Sendable {
    func export(_ spans: [SpanData]) async throws
    func shutdown() async
}
