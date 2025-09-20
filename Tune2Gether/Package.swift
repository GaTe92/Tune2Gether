// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Tune2Gether",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(name: "Core", targets: ["Core"]),
        .library(name: "Features", targets: ["Features"]),
        .library(name: "AppSupport", targets: ["AppSupport"])
    ],
    dependencies: [
        // Add future remote dependencies here.
    ],
    targets: [
        .target(name: "Core",
                resources: [.process("Resources")]),
        .target(name: "Features",
                dependencies: ["Core"]),
        .target(name: "AppSupport",
                dependencies: ["Core", "Features"]),
        .testTarget(name: "CoreTests", dependencies: ["Core"]),
        .testTarget(name: "FeatureTests", dependencies: ["Features"])
    ]
)
