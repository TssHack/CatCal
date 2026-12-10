// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CatCal",
    defaultLocalization: "fa",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(name: "CatCal", targets: ["CatCal"])
    ],
    targets: [
        .executableTarget(
            name: "CatCal",
            path: "Sources/CatCal",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
