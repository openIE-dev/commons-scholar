// swift-tools-version: 5.9
// CommonsScholar SwiftPM Release Manifest — Version 0.58.0
import PackageDescription

let package = Package(
    name: "CommonsScholar",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "CommonsScholar", targets: ["CommonsScholar"]),
    ],
    targets: [
        .target(name: "CommonsScholar"),
    ]
)
