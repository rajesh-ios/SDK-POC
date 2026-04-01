import Foundation

// MARK: - ObservabilityContainer

package final class ObservabilityContainer: @unchecked Sendable {
    package let tracer: TracerProtocol
    private let processor: BatchSpanProcessor
    private let lifecycle: UIApplicationLifecycleInstrumentation?
    private let hangDetector: HangDetector?
    private let crashReporter: CrashReporter?

    package init(
        tracer: TracerProtocol,
        processor: BatchSpanProcessor,
        lifecycle: UIApplicationLifecycleInstrumentation?,
        hangDetector: HangDetector?,
        crashReporter: CrashReporter?
    ) {
        self.tracer = tracer
        self.processor = processor
        self.lifecycle = lifecycle
        self.hangDetector = hangDetector
        self.crashReporter = crashReporter
    }

    package func start() async {
        await processor.start()
        lifecycle?.start()
        hangDetector?.start()
        crashReporter?.start()
    }

    package func shutdown() async {
        lifecycle?.stop()
        hangDetector?.stop()
        crashReporter?.stop()
        await processor.shutdown()
    }
}
