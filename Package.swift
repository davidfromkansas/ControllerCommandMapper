// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ControllerCommandMapper",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "ControllerCommandMapper", targets: ["ControllerCommandMapper"])
    ],
    targets: [
        .executableTarget(name: "ControllerCommandMapper")
    ]
)
