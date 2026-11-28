// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "I18nWriter",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "I18nWriter", targets: ["I18nWriter"])
    ],
    dependencies: [
    ],
    targets: [
        .executableTarget(
            name: "I18nWriter",
            dependencies: [],
            path: "Sources/I18nWriter"
        )
    ]
)
