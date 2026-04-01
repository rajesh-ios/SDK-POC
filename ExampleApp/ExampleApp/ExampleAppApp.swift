import SwiftUI

@main
struct ExampleAppApp: App {
    @State private var bootstrap = ObservabilityBootstrapModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(bootstrap)
                .task {
                    await bootstrap.configureIfNeeded()
                }
        }
    }
}
