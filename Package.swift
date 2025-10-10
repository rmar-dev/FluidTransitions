// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FluidTransitions",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "FluidTransitions",
            targets: ["FluidTransitions"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "FluidTransitions",
            dependencies: [],
            path: "Sources/FluidTransitions"
        ),
        .testTarget(
            name: "FluidTransitionsTests",
            dependencies: ["FluidTransitions"],
            path: "Tests/FluidTransitionsTests"
        ),
    ]
)
