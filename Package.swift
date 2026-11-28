// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "switchNative",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "switchNative", targets: ["switchNative"])
    ],
    dependencies: [
    ],
    targets: [
        .executableTarget(
            name: "switchNative",
            dependencies: [],
            path: "Sources/switchNative"
        )
    ]
)
