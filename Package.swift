// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "MirrorOn",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MirrorOn", targets: ["MirrorOn"])
    ],
    targets: [
        .executableTarget(
            name: "MirrorOn",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("ApplicationServices"),
                .linkedFramework("Carbon")
            ]
        )
    ]
)
