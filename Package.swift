// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "PomoCommit",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "PomoCommit"),
        .testTarget(name: "PomoCommitTests", dependencies: ["PomoCommit"]),
    ]
)
