import Foundation

// MARK: - NoOpSpanExporter

public struct NoOpSpanExporter: SpanExporter {
    public init() {}

    public func export(_ spans: [SpanData]) async throws {
        _ = spans
    }

    public func shutdown() async {}
}
