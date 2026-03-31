// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Ticker",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "Ticker", targets: ["TickerApp"])
    ],
    targets: [
        .executableTarget(
            name: "TickerApp",
            path: "Sources/TickerApp"
        )
    ]
)
