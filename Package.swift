// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Snowflake",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Snowflake", targets: ["Snowflake"])
    ],
    targets: [
        .executableTarget(
            name: "Snowflake",
            path: "Sources/Snowflake"
        )
    ]
)
