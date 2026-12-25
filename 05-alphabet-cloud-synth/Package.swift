// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AlphabetCloudSynth",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "AlphabetCloudSynthCore", targets: ["AlphabetCloudSynthCore"])
    ],
    targets: [
        .target(
            name: "AlphabetCloudSynthCore",
            path: "Sources",
            resources: [
                .copy("../Resources/PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
