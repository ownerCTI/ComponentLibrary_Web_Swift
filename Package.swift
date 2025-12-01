// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ComponentLibrary",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
        .visionOS(.v1)
    ],
    products: [
        .library(
            name: "ComponentLibrary",
            targets: ["ComponentLibrary"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "ComponentLibrary",
            dependencies: [],
            path: "Sources/ComponentLibrary"
        ),
        .testTarget(
            name: "ComponentLibraryTests",
            dependencies: ["ComponentLibrary"],
            path: "Tests/ComponentLibraryTests"
        ),
    ]
)

