// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Home",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Home",
            targets: ["Home"]
        )
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../CoreModels")
    ],
    targets: [
        .target(
            name: "Home",
            dependencies: ["DesignSystem", "CoreModels"],
            path: "Sources/Home"
        ),
        .testTarget(
            name: "HomeTests",
            dependencies: ["Home", "CoreModels"],
            path: "Tests/HomeTests"
        )
    ]
)
