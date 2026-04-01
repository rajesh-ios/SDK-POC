import Foundation

// MARK: - ConfigureObservabilityUseCase

package struct ConfigureObservabilityUseCase: Sendable {
    package init() {}

    package func execute(configuration: ObservabilityConfiguration) async throws -> ObservabilityContainer {
        if let endpoint = configuration.otlpEndpoint {
            guard let scheme = endpoint.scheme?.lowercased(), scheme == "https" || scheme == "http" else {
                throw ObservabilityError.invalidEndpoint(endpoint)
            }
        }

        let exporter = makeExporter(configuration: configuration)
        let processor = BatchSpanProcessor(
            exporter: exporter,
            maxBatchSize: configuration.maxExportBatchSize,
            exportInterval: configuration.exportInterval,
            isDebugLoggingEnabled: configuration.isDebugLoggingEnabled
        )

        let timeProvider = SystemTimeProvider()
        let tracer = DefaultTracer(
            resource: configuration.resource,
            timeProvider: timeProvider,
            recorder: processor
        )

        let lifecycle: UIApplicationLifecycleInstrumentation?
        if configuration.instrumentation.isLifecycleInstrumentationEnabled {
            lifecycle = UIApplicationLifecycleInstrumentation(
                tracer: tracer,
                isDebugLoggingEnabled: configuration.isDebugLoggingEnabled
            )
        } else {
            lifecycle = nil
        }

        let hangDetector: HangDetector?
        if configuration.instrumentation.isHangDetectionEnabled {
            hangDetector = HangDetector(
                tracer: tracer,
                isDebugLoggingEnabled: configuration.isDebugLoggingEnabled
            )
        } else {
            hangDetector = nil
        }

        let crashReporter: CrashReporter?
        if configuration.instrumentation.isCrashReportingEnabled {
            crashReporter = CrashReporter(isDebugLoggingEnabled: configuration.isDebugLoggingEnabled)
        } else {
            crashReporter = nil
        }

        return ObservabilityContainer(
            tracer: tracer,
            processor: processor,
            lifecycle: lifecycle,
            hangDetector: hangDetector,
            crashReporter: crashReporter
        )
    }

    private func makeExporter(configuration: ObservabilityConfiguration) -> SpanExporter {
        if let endpoint = configuration.otlpEndpoint {
            return OTLPHTTPSpanExporter(
                endpoint: endpoint,
                urlSession: URLSession(configuration: .ephemeral),
                isDebugLoggingEnabled: configuration.isDebugLoggingEnabled,
                maxRetries: configuration.otlpMaxRetries,
                initialBackoff: configuration.otlpInitialBackoff,
                maxBackoff: configuration.otlpMaxBackoff,
                instrumentationScopeName: configuration.otlpInstrumentationScopeName,
                instrumentationScopeVersion: configuration.otlpInstrumentationScopeVersion
            )
        }
        if configuration.isDebugLoggingEnabled {
            return ConsoleSpanExporter(isDebugLoggingEnabled: true)
        }
        return NoOpSpanExporter()
    }
}
