// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "VoiceDictation",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/argmaxinc/argmax-oss-swift.git", from: "1.0.0"),
        // Pinned below 1.16.0: newer releases use SwiftUI's `#Preview`/`@Entry` macros, whose
        // macro-plugin binaries ship inside Xcode.app and aren't available with Command Line Tools alone.
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", exact: "1.15.0"),
    ],
    targets: [
        .executableTarget(
            name: "VoiceDictation",
            dependencies: [
                .product(name: "WhisperKit", package: "argmax-oss-swift"),
                .product(name: "KeyboardShortcuts", package: "KeyboardShortcuts"),
            ]
        ),
        // `swift test` doesn't run under Command Line Tools alone (Swift Testing's runtime discovery
        // depends on Xcode's toolchain wiring) — this target will work once Xcode is installed.
        // Cleanup's logic was verified with a standalone script in the meantime.
        .testTarget(
            name: "VoiceDictationTests",
            dependencies: ["VoiceDictation"]
        ),
    ]
)
