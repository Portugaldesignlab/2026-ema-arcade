// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NumberMarimba",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "NumberMarimbaCore", targets: ["NumberMarimbaCore"])
    ],
    targets: [
        .target(
            name: "NumberMarimbaCore",
            path: "Sources",
            resources: [
                .copy("../Resources/PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
