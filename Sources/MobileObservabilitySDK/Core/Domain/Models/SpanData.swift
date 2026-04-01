import Foundation

// MARK: - SpanData

/// Immutable snapshot of a span suitable for export (OpenTelemetry `ReadableSpan` analogue).
public struct SpanData: Sendable, Hashable {
    public var context: SpanContext
    public var parentSpanID: SpanID?
    public var name: String
    public var kind: SpanKind
    public var startTimeUnixNanos: UInt64
    public var endTimeUnixNanos: UInt64?
    public var attributes: SpanAttributes
    public var status: SpanStatus
    public var resource: ResourceAttributes

    package init(
        context: SpanContext,
        parentSpanID: SpanID?,
        name: String,
        kind: SpanKind,
        startTimeUnixNanos: UInt64,
        endTimeUnixNanos: UInt64?,
        attributes: SpanAttributes,
        status: SpanStatus,
        resource: ResourceAttributes
    ) {
        self.context = context
        self.parentSpanID = parentSpanID
        self.name = name
        self.kind = kind
        self.startTimeUnixNanos = startTimeUnixNanos
        self.endTimeUnixNanos = endTimeUnixNanos
        self.attributes = attributes
        self.status = status
        self.resource = resource
    }
}
