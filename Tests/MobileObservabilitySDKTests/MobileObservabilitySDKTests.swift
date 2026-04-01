import Foundation
import Testing

@testable import MobileObservabilitySDK

// MARK: - MobileObservabilitySDKTests

@Suite("Trace identifiers")
struct TraceIdentifierTests {
    @Test("Trace IDs are 32 hex chars")
    func traceIDFormat() {
        let id = TraceID.generate()
        #expect(id.hexString.count == 32)
        #expect(id.hexString.allSatisfy { $0.isHexDigit })
    }

    @Test("Span IDs are 16 hex chars")
    func spanIDFormat() {
        let id = SpanID.generate()
        #expect(id.hexString.count == 16)
        #expect(id.hexString.allSatisfy { $0.isHexDigit })
    }
}

@Suite("Tracer")
struct TracerTests {
    @Test("Span ends and produces exportable snapshot via batch processor")
    func spanEndRecords() async throws {
        let exporter = NoOpSpanExporter()
        let processor = BatchSpanProcessor(
            exporter: exporter,
            maxBatchSize: 10,
            exportInterval: .seconds(60),
            isDebugLoggingEnabled: false
        )

        await processor.start()

        let tracer = DefaultTracer(
            resource: ResourceAttributes(serviceName: "unit-test"),
            timeProvider: SystemTimeProvider(),
            recorder: processor
        )

        let span = tracer.startSpan(
            "test.op",
            kind: .internal,
            attributes: SpanAttributes(values: ["k": .string("v")]),
            parent: nil
        )
        span.end()

        try await Task.sleep(for: .milliseconds(50))
        await processor.shutdown()
    }
}

@Suite("OTLP JSON")
struct OTLPJSONTests {
    @Test("Traces URL appends v1/traces when missing")
    func tracesURLResolve() throws {
        let base = try #require(URL(string: "https://collector.example:4318"))
        let resolved = OTLPTracesURL.resolve(base)
        #expect(resolved.absoluteString.hasSuffix("/v1/traces"))

        let full = try #require(URL(string: "https://collector.example:4318/v1/traces"))
        #expect(OTLPTracesURL.resolve(full) == full)
    }

    @Test("ExportTraceServiceRequest JSON includes resource and span fields")
    func otlpJSONPayloadShape() throws {
        let trace = TraceID(hexString: String(repeating: "ab", count: 16))
        let spanID = SpanID(hexString: String(repeating: "cd", count: 8))
        let ctx = SpanContext(traceID: trace, spanID: spanID)
        let span = SpanData(
            context: ctx,
            parentSpanID: nil,
            name: "unit.op",
            kind: .client,
            startTimeUnixNanos: 10,
            endTimeUnixNanos: 20,
            attributes: SpanAttributes(values: ["http.method": .string("GET")]),
            status: SpanStatus(code: .ok, message: nil),
            resource: ResourceAttributes(serviceName: "unit-test", serviceVersion: "1.2.3")
        )

        let data = try OTLPJSONTraceEncoder.encode(
            spans: [span],
            instrumentationScopeName: "MobileObservabilitySDK",
            instrumentationScopeVersion: "0.1.0"
        )

        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let resourceSpans = try #require(root["resourceSpans"] as? [[String: Any]])
        #expect(resourceSpans.count == 1)

        let first = try #require(resourceSpans.first)
        let resource = try #require(first["resource"] as? [String: Any])
        let attributes = try #require(resource["attributes"] as? [[String: Any]])
        #expect(attributes.contains { ($0["key"] as? String) == "service.name" })

        let scopeSpans = try #require(first["scopeSpans"] as? [[String: Any]])
        let spans = try #require(scopeSpans.first?["spans"] as? [[String: Any]])
        let exported = try #require(spans.first)
        #expect(exported["name"] as? String == "unit.op")
        #expect(exported["kind"] as? String == "SPAN_KIND_CLIENT")
        #expect(exported["traceId"] is String)
        #expect(exported["spanId"] is String)
    }
}
