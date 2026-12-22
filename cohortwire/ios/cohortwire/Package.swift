// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "cohortwire",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "cohortwire", targets: ["cohortwire"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        // Exact pin: each plugin release names the iOS SDK version it was tested with.
        .package(url: "https://github.com/tangotreelabs/ios-cohortwire-sdk", exact: "0.3.0"),
    ],
    targets: [
        .target(
            name: "cohortwire",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "CohortwireSDK", package: "ios-cohortwire-sdk"),
            ]
        )
    ]
)
