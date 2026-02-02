// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "IIIFManifesto",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .tvOS(.v18),
        .watchOS(.v11),
        .visionOS(.v2)
    ],
    products: [
        .library(
            name: "IIIFManifesto",
            targets: ["IIIFManifesto"]
        ),
        .library(
            name: "IIIFImage",
            targets: ["IIIFImage"]
        )
    ],
    targets: [
        .target(
            name: "IIIFImage",
            path: "Sources/IIIFImage"
        ),
        .target(
            name: "IIIFManifesto",
            dependencies: ["IIIFImage"],
            path: "Sources/IIIFManifesto"
        ),
        .testTarget(
            name: "IIIFImageTests",
            dependencies: ["IIIFImage"],
            path: "Tests/IIIFImageTests"
        ),
        .testTarget(
            name: "IIIFManifestoTests",
            dependencies: ["IIIFManifesto"],
            path: "Tests/IIIFManifestoTests",
            resources: [
                .copy("Fixtures")
            ]
        ),
    ]
)
