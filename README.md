# Merry for rootshell

This Swift package exposes the `Merry` library from [Merry 0.2.0 at a5eeb652](https://github.com/locez/merry/tree/a5eeb652d697ee7da27c330ca2e470b21f6b015e).
It pairs the Swift SDK and generated UniFFI bindings from that revision with the
Rust static libraries in `MerryFFI.xcframework`. It includes the virtual
terminal, syntax highlighting and Bash parsing. It omits the optional
`@Schemable` and `@Guide` macros and their SwiftSyntax dependency.

| Destination | Minimum OS | Architectures |
| --- | --- | --- |
| iOS and iOS Simulator | 18.0 | arm64 |
| Mac Catalyst | 18.0 | arm64, x86_64 |
| visionOS and visionOS Simulator | 26.0 | arm64 |

## Local testing

Add this directory as a local Swift package in Xcode and link the `Merry`
product. For SwiftPM with sibling checkouts, use the following dependency.

```swift
.package(path: "../merry-rootshell")
```

Add `.product(name: "Merry", package: "merry-rootshell")` to the consuming
target and use `import Merry`. The binary target supplies its own library
search path. Choose an Apple platform from the table when building.

## Artifacts

For local testing the manifest uses `Artifacts/MerryFFI.xcframework`.
The corresponding release asset is `Artifacts/MerryFFI.xcframework.zip`.
Both are ignored by Git. In a checkout without the unpacked framework,
SwiftPM requests the archive from the release URL in `Package.swift`
and verifies its SHA-256 checksum. That URL requires a published release.

To rebuild, check out the linked revision of Merry in a sibling directory.
This build used Xcode 27.3 with the visionOS SDK and Rust
`nightly-2026-12-02` with `rust-src`. From this package directory, run

```sh
(
  cd ../merry || exit 1
  MERRY_RUST_TOOLCHAIN=nightly-2026-12-02 \
    MERRY_XCFRAMEWORK_OUT="$PWD/../merry-rootshell/Artifacts" \
    bash sdks/swift/scripts/build-xcframework.sh --preset rootshell
) && bash scripts/package-xcframework.sh
```

The packaging script checks the header and module map under
`Headers/CMerryFFI/` in each slice, recreates the ZIP and prints its final
checksum. Xcode copies static library headers to a shared include directory.
This layout lets Merry and GhosttyKit coexist without both writing
`include/module.modulemap`. Use the checksum from this final step.

When changing revisions, refresh `Sources/Merry` (excluding `Macros.swift`)
and `Sources/MerryFFI` from the same upstream `sdks/swift/Sources` tree.
Set the release URL and checksum in `Package.swift` to match the new ZIP.

Merry is available under the [MIT](LICENSE-MIT) or
[Apache 2.0](LICENSE-APACHE) license.
