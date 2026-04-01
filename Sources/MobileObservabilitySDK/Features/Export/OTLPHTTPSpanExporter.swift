import Foundation

// MARK: - OTLPHTTPSpanExporter

/// OTLP over HTTP with **JSON** (`application/json`) encoding for `ExportTraceServiceRequest`.
public struct OTLPHTTPSpanExporter: SpanExporter {
    private let tracesURL: URL
    private let urlSession: URLSession
    private let isDebugLoggingEnabled: Bool
    private let maxRetries: Int
    private let initialBackoff: Duration
    private let maxBackoff: Duration
    private let instrumentationScopeName: String
    private let instrumentationScopeVersion: String

    /// - Parameters:
    ///   - endpoint: Base OTLP HTTP endpoint (e.g. `https://collector:4318`) or a full `/v1/traces` URL.
    ///   - urlSession: Prefer an ephemeral session for SDK isolation; `shared` is supported but not invalidated on shutdown.
    ///   - maxRetries: Retries after transient failures (5xx, 429); the first attempt is not a retry.
    public init(
        endpoint: URL,
        urlSession: URLSession = .shared,
        isDebugLoggingEnabled: Bool,
        maxRetries: Int = 3,
        initialBackoff: Duration = .milliseconds(200),
        maxBackoff: Duration = .seconds(5),
        instrumentationScopeName: String = "MobileObservabilitySDK",
        instrumentationScopeVersion: String = "0.1.0"
    ) {
        self.tracesURL = OTLPTracesURL.resolve(endpoint)
        self.urlSession = urlSession
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
        self.maxRetries = max(0, maxRetries)
        self.initialBackoff = initialBackoff
        self.maxBackoff = maxBackoff
        self.instrumentationScopeName = instrumentationScopeName
        self.instrumentationScopeVersion = instrumentationScopeVersion
    }

    public func export(_ spans: [SpanData]) async throws {
        guard !spans.isEmpty else { return }

        let body = try OTLPJSONTraceEncoder.encode(
            spans: spans,
            instrumentationScopeName: instrumentationScopeName,
            instrumentationScopeVersion: instrumentationScopeVersion
        )

        var request = URLRequest(url: tracesURL)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        SDKLogger.debug(
            "OTLP JSON export: \(spans.count) span(s) → \(tracesURL.absoluteString)",
            isEnabled: isDebugLoggingEnabled
        )

        var backoff = initialBackoff

        for attempt in 0 ... maxRetries {
            do {
                let (_, response) = try await urlSession.data(for: request)
                guard let http = response as? HTTPURLResponse else {
                    throw ObservabilityError.exportFailed("Missing HTTPURLResponse")
                }

                if (200 ... 299).contains(http.statusCode) {
                    return
                }

                if attempt < maxRetries, OTLPExportRetry.isRetryableHTTPStatus(http.statusCode) {
                    SDKLogger.debug(
                        "OTLP export retry \(attempt + 1)/\(maxRetries): HTTP \(http.statusCode)",
                        isEnabled: isDebugLoggingEnabled
                    )
                    try await Task.sleep(for: backoff)
                    backoff = min(durationMultiplyByTwo(backoff), maxBackoff)
                    continue
                }

                throw ObservabilityError.exportFailed("HTTP \(http.statusCode)")
            } catch {
                if attempt < maxRetries, shouldRetryTransportError(error) {
                    SDKLogger.debug(
                        "OTLP export retry \(attempt + 1)/\(maxRetries): \(error.localizedDescription)",
                        isEnabled: isDebugLoggingEnabled
                    )
                    try await Task.sleep(for: backoff)
                    backoff = min(durationMultiplyByTwo(backoff), maxBackoff)
                    continue
                }
                throw error
            }
        }
    }

    public func shutdown() async {
        if urlSession !== URLSession.shared {
            urlSession.invalidateAndCancel()
        }
    }

    private func shouldRetryTransportError(_ error: Error) -> Bool {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain {
            switch ns.code {
            case NSURLErrorTimedOut,
                 NSURLErrorCannotConnectToHost,
                 NSURLErrorNetworkConnectionLost,
                 NSURLErrorDNSLookupFailed,
                 NSURLErrorNotConnectedToInternet:
                return true
            default:
                return false
            }
        }
        return false
    }

    private func durationMultiplyByTwo(_ d: Duration) -> Duration {
        d + d
    }
}
