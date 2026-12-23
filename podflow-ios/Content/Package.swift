// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Content",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "Content", targets: ["Content"])
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../CoreModels")
    ],
    targets: [
        .target(
            name: "Content",
            dependencies: ["DesignSystem", "CoreModels"],
            path: "Sources/Content"
        ),
        .testTarget(
            name: "ContentTests",
            dependencies: ["Content", "CoreModels"],
            path: "Tests/ContentTests"
        )
    ]
)
