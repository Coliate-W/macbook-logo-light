// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LogoLight",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "LogoLight", targets: ["LogoLight"])
    ],
    targets: [
        .executableTarget(name: "LogoLight")
    ]
)
