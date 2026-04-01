// swift-tools-version: 6.0
// MobileObservabilitySDK — OpenTelemetry-style RUM instrumentation for Apple platforms.

import PackageDescription

let package = Package(
    name: "MobileObservabilitySDK",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .tvOS(.v17),
        .watchOS(.v10),
    ],
    products: [
        .library(
            name: "MobileObservabilitySDK",
            targets: ["MobileObservabilitySDK"]
        ),
    ],
    targets: [
        .target(
            name: "MobileObservabilitySDK",
            path: "Sources/MobileObservabilitySDK",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("StrictConcurrency"),
            ]
        ),
        .testTarget(
            name: "MobileObservabilitySDKTests",
            dependencies: ["MobileObservabilitySDK"],
            path: "Tests/MobileObservabilitySDKTests",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("StrictConcurrency"),
            ]
        ),
    ]
)
