// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "ToolBox",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "ToolBox",
            path: ".",
            exclude: ["Resources", "build.sh"],
            sources: ["App", "UI", "Tools"],
            linkerSettings: [
                .linkedFramework("CoreGraphics"),
                .linkedFramework("CoreVideo"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("ApplicationServices"),
            ]
        ),
    ]
)
