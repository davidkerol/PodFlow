// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Search",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "Search", targets: ["Search"])
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../CoreModels")
    ],
    targets: [
        .target(
            name: "Search",
            dependencies: ["DesignSystem", "CoreModels"],
            path: "Sources/Search"
        ),
        .testTarget(
            name: "SearchTests",
            dependencies: ["Search", "CoreModels"],
            path: "Tests/SearchTests"
        )
    ]
)
