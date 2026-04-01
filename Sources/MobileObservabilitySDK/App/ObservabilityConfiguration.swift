import Foundation

// MARK: - InstrumentationOptions

public struct InstrumentationOptions: Sendable, Hashable {
    public var isLifecycleInstrumentationEnabled: Bool
    public var isHangDetectionEnabled: Bool
    public var isCrashReportingEnabled: Bool

    public init(
        isLifecycleInstrumentationEnabled: Bool = true,
        isHangDetectionEnabled: Bool = false,
        isCrashReportingEnabled: Bool = false
    ) {
        self.isLifecycleInstrumentationEnabled = isLifecycleInstrumentationEnabled
        self.isHangDetectionEnabled = isHangDetectionEnabled
        self.isCrashReportingEnabled = isCrashReportingEnabled
    }
}

// MARK: - ObservabilityConfiguration

public struct ObservabilityConfiguration: Sendable {
    public var resource: ResourceAttributes
    public var otlpEndpoint: URL?
    /// Retries after the first failed OTLP HTTP export (5xx, 429, transient URL errors).
    public var otlpMaxRetries: Int
    public var otlpInitialBackoff: Duration
    public var otlpMaxBackoff: Duration
    public var otlpInstrumentationScopeName: String
    public var otlpInstrumentationScopeVersion: String
    public var exportInterval: Duration
    public var maxExportBatchSize: Int
    public var isDebugLoggingEnabled: Bool
    public var instrumentation: InstrumentationOptions

    public init(
        resource: ResourceAttributes,
        otlpEndpoint: URL? = nil,
        otlpMaxRetries: Int = 3,
        otlpInitialBackoff: Duration = .milliseconds(200),
        otlpMaxBackoff: Duration = .seconds(5),
        otlpInstrumentationScopeName: String = "MobileObservabilitySDK",
        otlpInstrumentationScopeVersion: String = "0.1.0",
        exportInterval: Duration = .seconds(5),
        maxExportBatchSize: Int = 64,
        isDebugLoggingEnabled: Bool = false,
        instrumentation: InstrumentationOptions = InstrumentationOptions()
    ) {
        self.resource = resource
        self.otlpEndpoint = otlpEndpoint
        self.otlpMaxRetries = otlpMaxRetries
        self.otlpInitialBackoff = otlpInitialBackoff
        self.otlpMaxBackoff = otlpMaxBackoff
        self.otlpInstrumentationScopeName = otlpInstrumentationScopeName
        self.otlpInstrumentationScopeVersion = otlpInstrumentationScopeVersion
        self.exportInterval = exportInterval
        self.maxExportBatchSize = maxExportBatchSize
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
        self.instrumentation = instrumentation
    }
}
