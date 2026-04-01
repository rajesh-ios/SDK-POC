import Foundation

#if canImport(UIKit)
import UIKit
#endif

// MARK: - HangDetector

/// Watchdog-style hang detection stub. Production implementations typically combine
/// runloop observers, `CADisplayLink`, and background sampling.
package final class HangDetector: @unchecked Sendable {
    private let tracer: TracerProtocol
    private let isDebugLoggingEnabled: Bool
    private var timer: Timer?

    package init(tracer: TracerProtocol, isDebugLoggingEnabled: Bool) {
        self.tracer = tracer
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
    }

    package func start() {
        #if canImport(UIKit)
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.timer?.invalidate()
            self.timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
                self?.ping()
            }
        }
        #else
        SDKLogger.debug("Hang detection requires UIKit on iOS; stub active.", isEnabled: isDebugLoggingEnabled)
        #endif
    }

    package func stop() {
        #if canImport(UIKit)
        DispatchQueue.main.async { [weak self] in
            self?.timer?.invalidate()
            self?.timer = nil
        }
        #endif
    }

    private func ping() {
        SDKLogger.debug("Hang detector heartbeat", isEnabled: isDebugLoggingEnabled)
        _ = tracer
    }
}
