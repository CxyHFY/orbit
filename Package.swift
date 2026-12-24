// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Orbit",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "OrbitApp", targets: ["OrbitApp"]),
        .executable(name: "orbit", targets: ["OrbitCLI"]),
        .library(name: "OrbitCore", targets: ["OrbitCore"])
    ],
    targets: [
        .target(
            name: "OrbitCore",
            path: "Sources/OrbitCore"
        ),
        .executableTarget(
            name: "OrbitApp",
            dependencies: ["OrbitCore"],
            path: "Sources/OrbitApp",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Carbon"),
                .linkedFramework("ServiceManagement")
            ]
        ),
        .executableTarget(
            name: "OrbitCLI",
            dependencies: ["OrbitCore"],
            path: "Sources/OrbitCLI"
        ),
        .testTarget(
            name: "OrbitCoreTests",
            dependencies: ["OrbitCore"],
            path: "Tests/OrbitCoreTests"
        )
    ]
)
