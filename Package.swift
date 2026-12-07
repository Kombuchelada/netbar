// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Netbar",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "NetbarKit"),
        .executableTarget(name: "Netbar", dependencies: ["NetbarKit"]),
        .testTarget(name: "NetbarKitTests", dependencies: ["NetbarKit"]),
    ]
)
