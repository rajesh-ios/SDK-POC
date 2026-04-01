import Foundation
import MobileObservabilitySDK
import Observation

@Observable
@MainActor
final class ObservabilityBootstrapModel {
    var statusMessage: String = "Not configured"
    var isConfigured: Bool = false
    var lastError: String?

    func configureIfNeeded() async {
        guard !isConfigured else { return }

        let config = ObservabilityConfiguration(
            resource: ResourceAttributes(
                serviceName: "ExampleApp",
                serviceVersion: "1.0.0",
                deploymentEnvironment: "dev"
            ),
            otlpEndpoint: nil,
            exportInterval: .seconds(3),
            maxExportBatchSize: 32,
            isDebugLoggingEnabled: true,
            instrumentation: InstrumentationOptions(
                isLifecycleInstrumentationEnabled: true,
                isHangDetectionEnabled: false,
                isCrashReportingEnabled: false
            )
        )

        do {
            try await MobileObservability.configure(config)
            isConfigured = true
            statusMessage = "SDK ready (console debug exporter)"
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            statusMessage = "Configure failed"
        }
    }

    func emitSampleSpan() {
        Task { @MainActor in
            do {
                let tracer = try MobileObservability.tracer()
                let span = tracer.startSpan(
                    "demo.tap",
                    kind: .internal,
                    attributes: SpanAttributes(values: ["ui.action": .string("sample_button")]),
                    parent: nil
                )
                span.end()
                statusMessage = "Emitted demo span"
            } catch {
                lastError = error.localizedDescription
            }
        }
    }
}
