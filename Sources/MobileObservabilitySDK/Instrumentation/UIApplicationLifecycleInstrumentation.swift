import Foundation

#if canImport(UIKit)
import UIKit
#endif

// MARK: - UIApplicationLifecycleInstrumentation

package final class UIApplicationLifecycleInstrumentation: @unchecked Sendable {
    private let tracer: TracerProtocol
    private let isDebugLoggingEnabled: Bool
    private var observers: [NSObjectProtocol] = []
    private let lock = NSLock()

    package init(tracer: TracerProtocol, isDebugLoggingEnabled: Bool) {
        self.tracer = tracer
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
    }

    package func start() {
        #if canImport(UIKit)
        lock.lock()
        defer { lock.unlock() }
        guard observers.isEmpty else { return }

        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.emitLifecycleSpan(name: "app.lifecycle.active")
        })
        observers.append(center.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.emitLifecycleSpan(name: "app.lifecycle.inactive")
        })
        observers.append(center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            self?.emitLifecycleSpan(name: "app.lifecycle.background")
        })
        observers.append(center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: .main) { [weak self] _ in
            self?.emitLifecycleSpan(name: "app.lifecycle.foreground")
        })
        #else
        SDKLogger.debug("UIKit not available; lifecycle instrumentation is a no-op.", isEnabled: isDebugLoggingEnabled)
        #endif
    }

    package func stop() {
        #if canImport(UIKit)
        lock.lock()
        let tokens = observers
        observers.removeAll()
        lock.unlock()

        let center = NotificationCenter.default
        for token in tokens {
            center.removeObserver(token)
        }
        #endif
    }

    private func emitLifecycleSpan(name: String) {
        let span = tracer.startSpan(
            name,
            kind: .internal,
            attributes: SpanAttributes(),
            parent: nil
        )
        span.end()
    }
}
