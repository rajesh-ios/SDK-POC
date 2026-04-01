import Foundation

// MARK: - CrashReporter

/// Crash capture is host-sensitive (signal handlers, Mach exceptions, third-party crash SDKs).
/// This type documents the integration seam and installs a minimal uncaught exception hook for debugging.
package final class CrashReporter: @unchecked Sendable {
    private let isDebugLoggingEnabled: Bool

    package init(isDebugLoggingEnabled: Bool) {
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
    }

    package func start() {
        NSSetUncaughtExceptionHandler { exception in
            SDKLogger.error("Uncaught exception: \(exception.name.rawValue) — \(exception.reason ?? "nil")")
        }
        SDKLogger.debug("CrashReporter installed (debug hook only).", isEnabled: isDebugLoggingEnabled)
    }

    package func stop() {
        NSSetUncaughtExceptionHandler(nil)
    }
}
