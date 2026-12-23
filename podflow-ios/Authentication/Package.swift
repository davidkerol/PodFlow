// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Authentication",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "Authentication",
            targets: ["Authentication"]
        )
    ],
    targets: [
        .target(
            name: "Authentication",
            path: "Sources/Authentication"
        ),
        .testTarget(
            name: "AuthenticationTests",
            dependencies: ["Authentication"],
            path: "Tests/AuthenticationTests"
        )
    ]
)
