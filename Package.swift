// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Raptor",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
    ],
    products: [
        .library(name: "Raptor", targets: ["Raptor"]),
        .library(name: "RaptorCore", targets: ["RaptorCore"]),
        .library(name: "RaptorMarkdown", targets: ["RaptorMarkdown"]),
        .library(name: "RaptorFormatting", targets: ["RaptorFormatting"]),
        .library(name: "RaptorResources", targets: ["RaptorResources"]),
        .library(name: "RaptorPublishing", targets: ["RaptorPublishing"]),
        .library(name: "RaptorHTML", targets: ["RaptorHTML"]),
        .library(name: "RaptorVapor", targets: ["RaptorVapor"]),
        .executable(name: "RaptorCLI", targets: ["RaptorCLI"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-markdown.git", from: "0.7.3"),
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.7.0"),
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.3.0"),
        .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.11.2"),
        .package(url: "https://github.com/vapor/vapor.git", from: "4.120.0")
    ],
    targets: [
        .target(name: "RaptorHTML"),
        .target(
            name: "RaptorCore",
            dependencies: [
                "RaptorHTML",
                .product(name: "OrderedCollections", package: "swift-collections")
            ],
            path: "Sources/Raptor"),
        .target(
            name: "RaptorMarkdown",
            dependencies: [
                "RaptorCore",
                .product(name: "Markdown", package: "swift-markdown")
            ]),
        .target(
            name: "RaptorFormatting",
            dependencies: [.product(name: "SwiftSoup", package: "swiftsoup")]),
        .target(
            name: "RaptorResources",
            dependencies: ["RaptorCore"],
            resources: [.copy("RaptorAssets")]),
        .target(
            name: "RaptorPublishing",
            dependencies: ["RaptorCore", "RaptorMarkdown", "RaptorFormatting", "RaptorResources"]),
        .target(
            name: "Raptor",
            dependencies: ["RaptorPublishing"],
            path: "Sources/RaptorFacade"),
        .target(
            name: "RaptorVapor",
            dependencies: [
                .byName(name: "Raptor"),
                .product(name: "Vapor", package: "vapor")
            ]),
        .executableTarget(
            name: "RaptorCLI",
            dependencies: [
                .byName(name: "Raptor"),
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]),
        .testTarget(
            name: "RaptorModulesTesting",
            dependencies: ["Raptor", "RaptorCore", "RaptorMarkdown", "RaptorFormatting", "RaptorResources"]),
        .testTarget(
            name: "RaptorTesting",
            dependencies: ["Raptor", "RaptorCore", "RaptorHTML", "RaptorPublishing"]),
        .testTarget(
            name: "RaptorCLITesting",
            dependencies: ["RaptorCLI"])
    ]
)
