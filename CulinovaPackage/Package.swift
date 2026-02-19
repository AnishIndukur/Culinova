// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CulinovaPackage",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "CulinovaFeature", targets: ["CulinovaFeature"]),
    ],
    targets: [
        .target(
            name: "CulinovaFeature",
            resources: [.process("Resources")]
        ),
        .testTarget(
            name: "CulinovaFeatureTests",
            dependencies: ["CulinovaFeature"]
        ),
    ]
)
