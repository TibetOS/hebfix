// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HebFix",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "HebFix", targets: ["HebFix"]),
    ],
    targets: [
        .target(name: "HebFixCore"),
        .executableTarget(name: "HebFix", dependencies: ["HebFixCore"]),
        .testTarget(name: "HebFixCoreTests", dependencies: ["HebFixCore"]),
    ]
)
