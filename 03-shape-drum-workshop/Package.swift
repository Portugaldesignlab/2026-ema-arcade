// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ShapeDrumWorkshop",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "ShapeDrumWorkshopCore", targets: ["ShapeDrumWorkshopCore"])
    ],
    targets: [
        .target(
            name: "ShapeDrumWorkshopCore",
            path: "Sources",
            resources: [
                .copy("../Resources/PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
