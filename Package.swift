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
        url: "https://github.com/kitknox/merry-rootshell/releases/download/v0.1.7/MerryFFI.xcframework.zip",
        checksum: "dd3d99b679370cf03426bf6237bef91ff10624c254adf41c720d431360eb3030"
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
