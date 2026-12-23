// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WatchDevModules",
    defaultLocalization: "fr",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "WatchDevCore", targets: ["WatchDevCore"]),
        .library(name: "WatchDevArchive", targets: ["WatchDevArchive"])
    ],
    dependencies: [
        .package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.20")
    ],
    targets: [
        .target(name: "WatchDevCore"),
        .target(name: "WatchDevArchive", dependencies: [.product(name: "ZIPFoundation", package: "ZIPFoundation")]),
        .testTarget(name: "WatchDevCoreTests", dependencies: ["WatchDevCore"]),
        .testTarget(name: "WatchDevArchiveTests", dependencies: ["WatchDevArchive", .product(name: "ZIPFoundation", package: "ZIPFoundation")])
    ]
)
