// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MoodRadio",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "MoodRadio", targets: ["MoodRadio"])
    ],
    targets: [
        .executableTarget(
            name: "MoodRadio",
            path: "MoodRadio",
            exclude: ["Info.plist", "Assets.xcassets"]
        )
    ]
)
