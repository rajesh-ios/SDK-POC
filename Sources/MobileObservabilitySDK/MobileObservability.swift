import Foundation

// MARK: - MobileObservability

public enum MobileObservability: Sendable {
    private static let state = LockedValue<ObservabilityContainer>()

    /// Configure the SDK once at process start (typically `AppDelegate` / `App.init`).
    public static func configure(_ configuration: ObservabilityConfiguration) async throws {
        try state.withLock { holder in
            guard holder == nil else {
                throw ObservabilityError.alreadyConfigured
            }
        }

        let container = try await ConfigureObservabilityUseCase().execute(configuration: configuration)

        try state.withLock { holder in
            guard holder == nil else {
                throw ObservabilityError.alreadyConfigured
            }
            holder = container
        }

        await container.start()
    }

    public static func tracer() throws -> TracerProtocol {
        try state.withLock { holder in
            guard let container = holder else {
                throw ObservabilityError.notConfigured
            }
            return container.tracer
        }
    }

    public static func shutdown() async {
        let container: ObservabilityContainer? = state.withLock { holder in
            let existing = holder
            holder = nil
            return existing
        }
        await container?.shutdown()
    }
}
