#!/bin/bash
# Copies the iOS SDK release pinned in Package.swift into the package, for apps that use CocoaPods.
# With --check, changes nothing and fails if the bundled copy differs from that release.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
frameworks="$root/cohortwire/ios/Frameworks"
repo="tangotreelabs/ios-cohortwire-sdk"

case "${1:-}" in
  "" | --check) ;;
  *)
    echo "usage: $0 [--check]" >&2
    exit 2
    ;;
esac

version="$(sed -nE 's/.*ios-cohortwire-sdk", exact: "([0-9.]+)".*/\1/p' "$root/cohortwire/ios/cohortwire/Package.swift")"
if [[ -z "$version" ]]; then
  echo "No exact ios-cohortwire-sdk version in Package.swift." >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# A stalled download fails and is tried again instead of hanging.
download() {
  curl -fsSL --connect-timeout 10 --speed-limit 1000 --speed-time 10 --retry 3 --retry-all-errors -o "$1" "$2"
}

raw="https://raw.githubusercontent.com/$repo/v$version"
download "$work/Package.swift" "$raw/Package.swift"
download "$work/sdk.zip" "https://github.com/$repo/releases/download/v$version/CohortwireSDK.xcframework.zip"
mkdir "$work/Frameworks"
download "$work/Frameworks/LICENSE" "$raw/LICENSE"

# The same checksum Swift Package Manager checks, so both kinds of app get the same binary.
expected="$(sed -nE 's/.*checksum: "([0-9a-f]{64})".*/\1/p' "$work/Package.swift")"
actual="$(shasum -a 256 "$work/sdk.zip" | awk '{print $1}')"
if [[ -z "$expected" || "$expected" != "$actual" ]]; then
  echo "Checksum mismatch for the iOS SDK $version: expected '$expected', got '$actual'." >&2
  exit 1
fi

ditto -x -k "$work/sdk.zip" "$work/Frameworks"
codesign --verify --strict "$work/Frameworks/CohortwireSDK.xcframework"

if [[ "${1:-}" == "--check" ]]; then
  if ! diff -r "$work/Frameworks" "$frameworks"; then
    echo "The bundled iOS SDK is not release $version. Run scripts/vendor-ios-sdk.sh." >&2
    exit 1
  fi
  echo "The bundled iOS SDK is release $version."
else
  rm -rf "$frameworks"
  cp -R "$work/Frameworks" "$frameworks"
  echo "Bundled the iOS SDK $version."
fi
