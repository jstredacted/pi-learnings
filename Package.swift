// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PiLearnings",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .executable(name: "PiLearnings", targets: ["PiLearnings"]),
    ],
    targets: [
        .executableTarget(
            name: "PiLearnings",
            path: "Sources/PiLearnings"
        ),
    ]
)
