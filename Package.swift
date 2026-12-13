// swift-tools-version: 6.2
import Foundation
import PackageDescription

// Use the unpacked build for local testing. Release checkouts fetch the same
// archive by checksum without requiring a Rust toolchain.
let artifact = "Artifacts/MerryFFI.xcframework"
let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let ffi: Target
if FileManager.default.fileExists(atPath: root.appendingPathComponent(artifact).path) {
    ffi = .binaryTarget(name: "CMerryFFI", path: artifact)
} else {
    ffi = .binaryTarget(
        name: "CMerryFFI",
        url: "https://github.com/kitknox/merry-rootshell/releases/download/v0.1.6/MerryFFI.xcframework.zip",
        checksum: "fb4a832e2927401b5ee36ec585dd90f6929ba4e0898e5de91869f2252ed932da"
    )
}

let package = Package(
    name: "merry-rootshell",
    platforms: [.iOS(.v18), .macCatalyst(.v18), .visionOS(.v26)],
    products: [.library(name: "Merry", targets: ["Merry"])],
    targets: [
        ffi,
        .target(
            name: "MerryFFI",
            dependencies: ["CMerryFFI"],
            swiftSettings: [.swiftLanguageMode(.v5)],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("CoreFoundation"),
                .linkedFramework("Security"),
                .linkedFramework("SystemConfiguration"),
            ]
        ),
        .target(name: "Merry", dependencies: ["MerryFFI"]),
    ]
)
