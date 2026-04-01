import Foundation

// MARK: - TimeProvider

package protocol TimeProvider: Sendable {
    func nowUnixNanos() -> UInt64
}

package struct SystemTimeProvider: TimeProvider {
    package init() {}

    package func nowUnixNanos() -> UInt64 {
        UInt64(Date().timeIntervalSince1970 * 1_000_000_000.0)
    }
}
