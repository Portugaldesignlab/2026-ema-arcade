// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AnimalOrchestraPond",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "AnimalOrchestraPondCore", targets: ["AnimalOrchestraPondCore"])
    ],
    targets: [
        .target(
            name: "AnimalOrchestraPondCore",
            path: "Sources",
            resources: [
                .copy("../Resources/PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
