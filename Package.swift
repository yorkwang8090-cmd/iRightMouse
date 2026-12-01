// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "iRightMouse",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "iRightMouseCore",
            targets: ["iRightMouseCore"]
        ),
        .executable(
            name: "iRightMouseApp",
            targets: ["iRightMouseApp"]
        )
    ],
    dependencies: [],
    targets: [
        .target(
            name: "iRightMouseCore",
            dependencies: [],
            path: "Sources/iRightMouseCore"
        ),
        .executableTarget(
            name: "iRightMouseApp",
            dependencies: ["iRightMouseCore"],
            path: "iRightMouseApp",
            exclude: [
                "Info.plist",
                "iRightMouseApp.entitlements"
            ]
        ),
        .testTarget(
            name: "iRightMouseCoreTests",
            dependencies: ["iRightMouseCore"],
            path: "Tests/iRightMouseCoreTests"
        ),
    ]
)
