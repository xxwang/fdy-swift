// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Nico",
    platforms: [
        .iOS(.v18),
    ],
    products: [
        .library(name: "Nico", targets: ["Nico"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Nico",
            dependencies: [],
            path: "Sources/Nico",
            swiftSettings: [
                .swiftLanguageMode(.v5),
            ]
        ),
    ]
)
