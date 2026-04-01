import Foundation
import os.lock

/// Thread-safe mutable storage for SDK bootstrap state.
package final class LockedValue<T: Sendable>: @unchecked Sendable {
    private var value: T?
    private var lock = os_unfair_lock()

    package init(_ initial: T? = nil) {
        value = initial
    }

    package func withLock<R>(_ body: (inout T?) throws -> R) rethrows -> R {
        os_unfair_lock_lock(&lock)
        defer { os_unfair_lock_unlock(&lock) }
        return try body(&value)
    }
}
