import Foundation
import os

// MARK: - SDKLogger

enum SDKLogger {
    private static let logger = Logger(subsystem: "com.mobileobservability.sdk", category: "core")

    static func debug(_ message: String, isEnabled: Bool) {
        guard isEnabled else { return }
        logger.debug("\(message, privacy: .public)")
    }

    static func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }
}
