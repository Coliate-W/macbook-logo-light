// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LogoLight",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "LogoLight", targets: ["LogoLight"]),
        .executable(name: "LogoLightHelper", targets: ["LogoLightHelper"])
    ],
    targets: [
        .target(name: "LogoLightShared"),
        .executableTarget(name: "LogoLight", dependencies: ["LogoLightShared"]),
        .executableTarget(name: "LogoLightHelper", dependencies: ["LogoLightShared"])
    ]
)
