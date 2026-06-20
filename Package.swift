// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AetherriteKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        // Each shared module is its own product so apps depend only on what they need.
        .library(name: "BrandLogos", targets: ["BrandLogos"]),
        // The Manawell usage contract (UsageSnapshot/ConnectionProfile) shared by the
        // iOS app, its widgets, and the macOS agent. Dependency-free, pure Foundation.
        .library(name: "ManawellCore", targets: ["ManawellCore"]),
    ],
    targets: [
        .target(
            name: "BrandLogos",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "BrandLogosTests",
            dependencies: ["BrandLogos"]
        ),
        .target(
            name: "ManawellCore"
        ),
        .testTarget(
            name: "ManawellCoreTests",
            dependencies: ["ManawellCore"]
        ),
    ]
)
