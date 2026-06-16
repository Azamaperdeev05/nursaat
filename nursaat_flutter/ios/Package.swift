// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "NurSaatLiquidGlass",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "NurSaatLiquidGlass",
            targets: ["NurSaatLiquidGlass"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/BarredEwe/LiquidGlass.git", from: "0.8.0")
    ],
    targets: [
        .target(
            name: "NurSaatLiquidGlass",
            dependencies: ["LiquidGlass"],
            path: "NurSaatLiquidGlass"
        ),
    ]
)
