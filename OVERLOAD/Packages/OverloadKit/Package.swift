// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OverloadKit",
    defaultLocalization: "es",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [
        .library(name: "OverloadKit", targets: ["OverloadKit"])
    ],
    targets: [
        .target(name: "OverloadKit"),
        .testTarget(name: "OverloadKitTests", dependencies: ["OverloadKit"])
    ]
)
