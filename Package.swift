// swift-tools-version:5.10
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "lical",
    platforms: [
        .macOS(.v11),
    ],
    products: [
        .executable(
            name: "lical",
            targets: ["lical"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0"),
    ],
    targets: [
        // Calendar access, slot finding and date parsing, everything the commands sit on top of.
        .target(
            name: "licalLib"),
        // The lical binary, argument parsing and output.
        .executableTarget(
            name: "lical",
            dependencies: [
                "licalLib",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]),
        .testTarget(
            name: "licalLibTests",
            dependencies: ["licalLib"]),
    ]
)
