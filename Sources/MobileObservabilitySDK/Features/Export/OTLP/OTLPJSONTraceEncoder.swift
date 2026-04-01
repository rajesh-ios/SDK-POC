import Foundation

// MARK: - OTLPJSONTraceEncoder

/// Encodes `SpanData` batches into OTLP HTTP JSON (`ExportTraceServiceRequest`).
enum OTLPJSONTraceEncoder {
    static func encode(
        spans: [SpanData],
        instrumentationScopeName: String,
        instrumentationScopeVersion: String
    ) throws -> Data {
        guard let first = spans.first else {
            return try JSONEncoder.otlp.encode(OTLPExportTraceServiceRequest(resourceSpans: []))
        }

        let resource = try makeResource(from: first.resource)
        let otlpSpans: [OTLPSpan] = try spans.map { try makeSpan($0) }

        let scopeSpans = OTLPScopeSpans(
            scope: OTLPInstrumentationScope(
                name: instrumentationScopeName,
                version: instrumentationScopeVersion
            ),
            spans: otlpSpans
        )

        let resourceSpans = OTLPResourceSpans(
            resource: resource,
            scopeSpans: [scopeSpans]
        )

        let request = OTLPExportTraceServiceRequest(resourceSpans: [resourceSpans])
        return try JSONEncoder.otlp.encode(request)
    }

    private static func makeResource(from resource: ResourceAttributes) throws -> OTLPResource {
        var attributes: [OTLPKeyValue] = [
            OTLPKeyValue(key: "service.name", value: .string(resource.serviceName)),
        ]
        if let serviceVersion = resource.serviceVersion {
            attributes.append(OTLPKeyValue(key: "service.version", value: .string(serviceVersion)))
        }
        if let deploymentEnvironment = resource.deploymentEnvironment {
            attributes.append(
                OTLPKeyValue(key: "deployment.environment", value: .string(deploymentEnvironment))
            )
        }
        for (key, value) in resource.extra.sorted(by: { $0.key < $1.key }) {
            attributes.append(OTLPKeyValue(key: key, value: OTLPAnyValue(from: value)))
        }
        return OTLPResource(attributes: attributes)
    }

    private static func makeSpan(_ span: SpanData) throws -> OTLPSpan {
        let traceId = try HexData.otlpBase64ID(hex: span.context.traceID.hexString, expectedByteCount: 16)
        let spanId = try HexData.otlpBase64ID(hex: span.context.spanID.hexString, expectedByteCount: 8)
        let parentSpanId: String?
        if let parent = span.parentSpanID {
            parentSpanId = try HexData.otlpBase64ID(hex: parent.hexString, expectedByteCount: 8)
        } else {
            parentSpanId = nil
        }

        let endNanos = span.endTimeUnixNanos ?? span.startTimeUnixNanos

        var attributes: [OTLPKeyValue] = []
        for (key, value) in span.attributes.values.sorted(by: { $0.key < $1.key }) {
            attributes.append(OTLPKeyValue(key: key, value: OTLPAnyValue(from: value)))
        }

        let status = OTLPStatus(from: span.status)

        return OTLPSpan(
            traceId: traceId,
            spanId: spanId,
            parentSpanId: parentSpanId,
            name: span.name,
            kind: span.kind.rawValue,
            startTimeUnixNano: String(span.startTimeUnixNanos),
            endTimeUnixNano: String(endNanos),
            attributes: attributes,
            status: status
        )
    }
}

// MARK: - JSONEncoder

private extension JSONEncoder {
    static var otlp: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}

// MARK: - OTLP DTOs (JSON / protobuf JSON mapping)

private struct OTLPExportTraceServiceRequest: Encodable {
    let resourceSpans: [OTLPResourceSpans]
}

private struct OTLPResourceSpans: Encodable {
    let resource: OTLPResource
    let scopeSpans: [OTLPScopeSpans]
}

private struct OTLPResource: Encodable {
    let attributes: [OTLPKeyValue]
}

private struct OTLPScopeSpans: Encodable {
    let scope: OTLPInstrumentationScope
    let spans: [OTLPSpan]
}

private struct OTLPInstrumentationScope: Encodable {
    let name: String
    let version: String?
}

private struct OTLPSpan: Encodable {
    let traceId: String
    let spanId: String
    let parentSpanId: String?
    let name: String
    let kind: String
    let startTimeUnixNano: String
    let endTimeUnixNano: String
    let attributes: [OTLPKeyValue]
    let status: OTLPStatus
}

private struct OTLPKeyValue: Encodable {
    let key: String
    let value: OTLPAnyValue
}

private struct OTLPStatus: Encodable {
    let code: String
    let message: String?

    init(from status: SpanStatus) {
        switch status.code {
        case .unset:
            self.init(code: "STATUS_CODE_UNSET", message: status.message)
        case .ok:
            self.init(code: "STATUS_CODE_OK", message: status.message)
        case .error:
            self.init(code: "STATUS_CODE_ERROR", message: status.message)
        }
    }

    private init(code: String, message: String?) {
        self.code = code
        self.message = message
    }
}

private enum OTLPAnyValue: Encodable {
    case string(String)
    case bool(Bool)
    case int(Int64)
    case double(Double)

    init(from value: AttributeValue) {
        switch value {
        case .string(let string):
            self = .string(string)
        case .bool(let bool):
            self = .bool(bool)
        case .int(let int):
            self = .int(int)
        case .double(let double):
            self = .double(double)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .string(let value):
            try container.encode(value, forKey: .stringValue)
        case .bool(let value):
            try container.encode(value, forKey: .boolValue)
        case .int(let value):
            try container.encode(String(value), forKey: .intValue)
        case .double(let value):
            try container.encode(value, forKey: .doubleValue)
        }
    }

    private enum CodingKeys: String, CodingKey {
        case stringValue
        case boolValue
        case intValue
        case doubleValue
    }
}
