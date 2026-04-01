import Foundation

// MARK: - ObservabilityError

public enum ObservabilityError: Error, LocalizedError, Sendable {
    case notConfigured
    case alreadyConfigured
    case invalidEndpoint(URL?)
    case exportFailed(String)

    public var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "MobileObservability has not been configured. Call configure(_:) at launch."
        case .alreadyConfigured:
            return "MobileObservability was already configured; reconfiguration is not supported."
        case .invalidEndpoint(let url):
            if let url {
                return "Invalid OTLP endpoint: \(url.absoluteString)"
            }
            return "Invalid OTLP endpoint."
        case .exportFailed(let reason):
            return "Span export failed: \(reason)"
        }
    }
}
