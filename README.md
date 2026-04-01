# MobileObservabilitySDK

Swift package for **mobile observability** on Apple platforms: **tracing-style spans**, **batch export**, and **OTLP over HTTP (JSON)**—aligned with common **OpenTelemetry** collector expectations. Suitable as a foundation for **real-user monitoring (RUM)** and performance instrumentation.

## Requirements

- **Swift 6**
- **Xcode 16+** (recommended)
- **iOS 17+**, **macOS 14+**, **tvOS 17+**, **watchOS 10+**

## Features

- **Tracer API** — create spans with attributes, parent context, and status
- **Batch span processor** — configurable batch size and export interval
- **Exporters** — `NoOp`, console (debug), **OTLP HTTP JSON** with retries (5xx, 429, transient URL errors)
- **Instrumentation hooks** — UIKit lifecycle (iOS), hang detection and crash reporting **stubs** for extension
- **Swift Testing** unit tests

## Repository layout

| Path | Description |
|------|-------------|
| `Package.swift` | Swift Package Manager manifest |
| `Sources/MobileObservabilitySDK/` | Library source |
| `Tests/MobileObservabilitySDKTests/` | Tests |
| `ExampleApp/` | Sample iOS app (XcodeGen + local package dependency) |
| `.github/workflows/ci.yml` | CI (`swift build`, `swift test`) |

## Add to your app (Swift Package Manager)

1. In Xcode: **File → Add Package Dependencies…**
2. Enter your Git repository URL (or **Add Local…** and select this repo folder).
3. Add the **`MobileObservabilitySDK`** product to your app target.

### Minimal usage

Configure once at launch (for example from `App` or `@main`):

```swift
import MobileObservabilitySDK

let config = ObservabilityConfiguration(
    resource: ResourceAttributes(
        serviceName: "MyApp",
        serviceVersion: "1.0.0"
    ),
    otlpEndpoint: nil,
    isDebugLoggingEnabled: true
)

try await MobileObservability.configure(config)

let tracer = try MobileObservability.tracer()
let span = tracer.startSpan(
    "my.operation",
    kind: .internal,
    attributes: SpanAttributes(values: ["key": .string("value")]),
    parent: nil
)
span.end()
```

### OTLP endpoint

Set `otlpEndpoint` to your collector’s base URL (for example `https://collector.example:4318`). The SDK resolves **`/v1/traces`** when the path does not already end with it.

Optional tuning on `ObservabilityConfiguration`:

- `otlpMaxRetries`, `otlpInitialBackoff`, `otlpMaxBackoff`
- `otlpInstrumentationScopeName`, `otlpInstrumentationScopeVersion`
- `exportInterval`, `maxExportBatchSize`
- `instrumentation` — lifecycle / hang / crash toggles

With **no** `otlpEndpoint` and **`isDebugLoggingEnabled: true`**, exports go to the **console** exporter for local debugging.

### Shutdown

When tearing down (optional):

```swift
await MobileObservability.shutdown()
```

## Build and test (command line)

From the repository root:

```bash
swift build
swift test
```

## Example iOS app

The **`ExampleApp/`** directory contains a SwiftUI demo wired to the local package.

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if you change **`ExampleApp/project.yml`**:

   ```bash
   brew install xcodegen
   ```

2. Open **`ExampleApp/ExampleApp.xcodeproj`** in Xcode (regenerate with `cd ExampleApp && xcodegen generate` after editing `project.yml`).

3. Select an iOS Simulator and **Run** (⌘R).

## CI

GitHub Actions runs **`swift build`** and **`swift test`** on pushes and pull requests to **`main`**.

## License

Add a `LICENSE` file to your repository before publishing (this README does not impose a license).

## Contributing

Issues and pull requests are welcome. Please run **`swift test`** before submitting changes.
