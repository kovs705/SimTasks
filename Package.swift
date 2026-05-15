// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "SimTasks",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "SimTasks", targets: ["SimTasks"])
    ],
    targets: [
        .executableTarget(
            name: "SimTasks",
            path: "Sources/SimTasks"
        )
    ]
)
