import Foundation

// MARK: - ConsoleSpanExporter

/// Debug exporter; avoids `print` in production pipelines by routing through `SDKLogger`.
public struct ConsoleSpanExporter: SpanExporter {
    private let isDebugLoggingEnabled: Bool

    public init(isDebugLoggingEnabled: Bool) {
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
    }

    public func export(_ spans: [SpanData]) async throws {
        for span in spans {
            let line =
                "[span] \(span.name) trace=\(span.context.traceID.hexString) span=\(span.context.spanID.hexString)"
            SDKLogger.debug(line, isEnabled: isDebugLoggingEnabled)
        }
    }

    public func shutdown() async {}
}
