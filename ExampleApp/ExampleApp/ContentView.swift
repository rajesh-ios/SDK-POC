import SwiftUI

struct ContentView: View {
    @Environment(ObservabilityBootstrapModel.self) private var bootstrap

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("MobileObservabilitySDK")
                    .font(.title2.weight(.semibold))

                Group {
                    LabeledContent("Status") {
                        Text(bootstrap.statusMessage)
                    }
                    if let error = bootstrap.lastError {
                        LabeledContent("Error") {
                            Text(error)
                                .foregroundStyle(.red)
                        }
                    }
                }
                .font(.body)

                Button("Emit sample span") {
                    bootstrap.emitSampleSpan()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!bootstrap.isConfigured)

                Text(
                    "With no OTLP URL, the SDK uses the debug console exporter when " +
                        "isDebugLoggingEnabled is true. Set otlpEndpoint to send JSON to a collector."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)

                Spacer()
            }
            .padding()
            .navigationTitle("Demo")
        }
    }
}

#Preview {
    ContentView()
        .environment(ObservabilityBootstrapModel())
}
