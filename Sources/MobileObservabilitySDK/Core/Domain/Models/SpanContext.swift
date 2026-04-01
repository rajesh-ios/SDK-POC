import Foundation

// MARK: - SpanContext

public struct SpanContext: Hashable, Sendable {
    public let traceID: TraceID
    public let spanID: SpanID
    public let traceFlags: UInt8

    package init(traceID: TraceID, spanID: SpanID, traceFlags: UInt8 = 0x01) {
        self.traceID = traceID
        self.spanID = spanID
        self.traceFlags = traceFlags
    }

    package static func create() -> SpanContext {
        let traceID = TraceID.generate()
        let spanID = SpanID.generate()
        return SpanContext(traceID: traceID, spanID: spanID)
    }

    package func creatingChild() -> SpanContext {
        SpanContext(traceID: traceID, spanID: .generate(), traceFlags: traceFlags)
    }
}
