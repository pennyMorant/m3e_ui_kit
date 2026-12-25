// swift-tools-version: 6.0
//
// The SwiftUI kit. SwiftPM reads a package only from its repository's root,
// so this manifest sits here and points into swift/.
import PackageDescription

let package = Package(
    name: "M3EUIKit",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v18),
        // Built on the Mac too, so its tests run there without a simulator;
        // the kit's look is iOS's.
        .macOS(.v15),
    ],
    products: [
        .library(name: "M3EUIKit", targets: ["M3EUIKit"]),
    ],
    targets: [
        .target(
            name: "M3EUIKit",
            path: "swift/Sources/M3EUIKit"
        ),
        .testTarget(
            name: "M3EUIKitTests",
            dependencies: ["M3EUIKit"],
            path: "swift/Tests/M3EUIKitTests"
        ),
    ],
    swiftLanguageModes: [.v6]
)
