// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CasioCalculator",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "CasioCalculator",
            path: "CasioCalculator"
        ),
        .testTarget(
            name: "CasioCalculatorTests",
            dependencies: ["CasioCalculator"],
            path: "Tests/CasioCalculatorTests"
        )
    ]
)
