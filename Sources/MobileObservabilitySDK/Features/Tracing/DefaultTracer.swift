import Foundation

// MARK: - DefaultTracer

public final class DefaultTracer: TracerProtocol, @unchecked Sendable {
    private let resource: ResourceAttributes
    private let timeProvider: TimeProvider
    private let recorder: SpanRecording

    package init(
        resource: ResourceAttributes,
        timeProvider: TimeProvider,
        recorder: SpanRecording
    ) {
        self.resource = resource
        self.timeProvider = timeProvider
        self.recorder = recorder
    }

    public func startSpan(
        _ name: String,
        kind: SpanKind,
        attributes: SpanAttributes,
        parent: SpanContext?
    ) -> Span {
        let context: SpanContext
        let parentSpanID: SpanID?
        if let parent {
            context = parent.creatingChild()
            parentSpanID = parent.spanID
        } else {
            context = SpanContext.create()
            parentSpanID = nil
        }

        return Span(
            name: name,
            kind: kind,
            context: context,
            parentSpanID: parentSpanID,
            attributes: attributes,
            resource: resource,
            timeProvider: timeProvider,
            recorder: recorder
        )
    }
}
