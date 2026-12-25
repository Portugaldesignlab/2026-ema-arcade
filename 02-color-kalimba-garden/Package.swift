// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ColorKalimbaGarden",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "ColorKalimbaGardenCore", targets: ["ColorKalimbaGardenCore"])
    ],
    targets: [
        .target(
            name: "ColorKalimbaGardenCore",
            path: "Sources",
            resources: [
                .copy("../Resources/PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
