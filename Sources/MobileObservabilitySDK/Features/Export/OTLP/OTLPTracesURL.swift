import Foundation

// MARK: - OTLPTracesURL

enum OTLPTracesURL {
    /// Resolves the OTLP HTTP traces URL. If `base` already targets `/v1/traces`, it is returned unchanged;
    /// otherwise `v1/traces` is appended (per OpenTelemetry HTTP spec).
    static func resolve(_ base: URL) -> URL {
        let path = base.path
        if path.hasSuffix("/v1/traces") {
            return base
        }
        return base.appendingPathComponent("v1/traces")
    }
}
