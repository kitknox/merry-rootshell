#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../Artifacts"
framework=MerryFFI.xcframework

# Xcode merges static XCFramework headers into a shared include directory.
# Keep CMerryFFI's module map and its relative header together under that root.
for headers in "$framework"/*/Headers; do
    if [[ -f "$headers/module.modulemap" ]]; then
        mkdir "$headers/CMerryFFI"
        mv "$headers/CMerryFFI.h" "$headers/module.modulemap" "$headers/CMerryFFI/"
    fi
    test -f "$headers/CMerryFFI/CMerryFFI.h"
    test -f "$headers/CMerryFFI/module.modulemap"
done

# Write a fresh ZIP so the original top-level module maps cannot survive.
staging=$(mktemp -d)
trap 'rm -rf "$staging"' EXIT
ditto -c -k --norsrc --keepParent "$framework" "$staging/$framework.zip"
mv "$staging/$framework.zip" "$framework.zip"
swift package compute-checksum "$framework.zip"
