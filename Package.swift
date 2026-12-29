// swift-tools-version: 5.5
import PackageDescription

let package = Package(
    name: "FDFullscreenPopGesture",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "FDFullscreenPopGesture", targets: ["FDFullscreenPopGesture"]),
    ],
    targets: [
        .target(
            name: "FDFullscreenPopGesture",
            path: "FDFullscreenPopGesture",
            publicHeadersPath: ".",
            linkerSettings: [.linkedFramework("UIKit")]
        ),
    ]
)
