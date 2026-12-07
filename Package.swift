// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Sawbar",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "ArcadeCore"),
        .executableTarget(name: "Sawbar", dependencies: ["ArcadeCore"]),
        .testTarget(name: "ArcadeCoreTests", dependencies: ["ArcadeCore"]),
    ]
)
