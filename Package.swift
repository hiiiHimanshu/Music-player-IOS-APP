// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MusicPlayer",
    platforms: [.iOS(.v14), .macOS(.v11)],
    products: [
        .library(
            name: "MusicPlayer",
            targets: ["MusicPlayer"]),
        .executable(
            name: "MusicPlayerExample",
            targets: ["MusicPlayerExample"]),
    ],
    dependencies: [
        // No external dependencies - using pure Swift and Combine
    ],
    targets: [
        .target(
            name: "MusicPlayer",
            dependencies: []
        ),
        .executableTarget(
            name: "MusicPlayerExample",
            dependencies: ["MusicPlayer"]
        ),
        .testTarget(
            name: "MusicPlayerTests",
            dependencies: ["MusicPlayer"]
        ),
    ]
)
