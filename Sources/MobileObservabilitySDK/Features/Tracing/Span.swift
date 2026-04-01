import Foundation
import os.lock

// MARK: - Span

public final class Span: @unchecked Sendable {
    private final class State: @unchecked Sendable {
        var ended = false
        var attributes: SpanAttributes
        var status: SpanStatus

        init(attributes: SpanAttributes, status: SpanStatus) {
            self.attributes = attributes
            self.status = status
        }
    }

    private let lock = OSAllocatedUnfairLock(initialState: State(attributes: .init(), status: .init()))
    private let name: String
    private let kind: SpanKind
    private let context: SpanContext
    private let parentSpanID: SpanID?
    private let resource: ResourceAttributes
    private let timeProvider: TimeProvider
    private let recorder: SpanRecording
    private let startTimeUnixNanos: UInt64

    package init(
        name: String,
        kind: SpanKind,
        context: SpanContext,
        parentSpanID: SpanID?,
        attributes: SpanAttributes,
        resource: ResourceAttributes,
        timeProvider: TimeProvider,
        recorder: SpanRecording
    ) {
        self.name = name
        self.kind = kind
        self.context = context
        self.parentSpanID = parentSpanID
        self.resource = resource
        self.timeProvider = timeProvider
        self.recorder = recorder
        startTimeUnixNanos = timeProvider.nowUnixNanos()
        lock.withLock { state in
            state.attributes = attributes
        }
    }

    public var spanContext: SpanContext { context }

    public func setAttribute(_ key: String, value: AttributeValue) {
        lock.withLock { state in
            guard !state.ended else { return }
            state.attributes.set(key, value: value)
        }
    }

    public func setStatus(_ status: SpanStatus) {
        lock.withLock { state in
            guard !state.ended else { return }
            state.status = status
        }
    }

    public func end() {
        let snapshot: SpanData? = lock.withLock { state in
            guard !state.ended else { return nil }
            state.ended = true
            let endTime = timeProvider.nowUnixNanos()
            return SpanData(
                context: context,
                parentSpanID: parentSpanID,
                name: name,
                kind: kind,
                startTimeUnixNanos: startTimeUnixNanos,
                endTimeUnixNanos: endTime,
                attributes: state.attributes,
                status: state.status,
                resource: resource
            )
        }
        guard let snapshot else { return }
        Task { await recorder.recordEndedSpan(snapshot) }
    }
}
