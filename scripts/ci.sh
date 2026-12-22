#!/bin/bash
# The checks to run before every push, on a Mac with Flutter, Xcode, CocoaPods, an iPhone simulator and the Android SDK.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
package="$root/cohortwire"
example="$package/example"

step() { printf '\n== %s\n' "$1"; }

step "Licenses match"
cmp "$root/LICENSE" "$package/LICENSE"

step "No AI-tool trailers in commit messages"
if git -C "$root" rev-parse -q --verify HEAD >/dev/null &&
  git -C "$root" log --format=%B | grep -iqE '^co-authored-by:|generated with \[?claude'; then
  echo "A commit message carries an AI-tool trailer." >&2
  exit 1
fi

step "No API keys or internal references in the repo"
if git -C "$root" grep --untracked -nIE 'pk_(ios|android)_[A-Za-z0-9]{12,}|ADR-[0-9]{4}|BigQuery' -- ':!scripts/ci.sh'; then
  echo "Remove the lines above: the repo is customer-facing." >&2
  exit 1
fi

step "The bundled iOS SDK is the pinned release"
"$root/scripts/vendor-ios-sdk.sh" --check

cd "$package"

step "Dart: format, analyze, test"
flutter pub get
# Pigeon writes its own formatting; the generated file is checked against a fresh run below.
find lib test pigeons example/lib example/integration_test -name '*.dart' ! -name '*.g.dart' -print0 |
  xargs -0 dart format --output=none --set-exit-if-changed
flutter analyze
flutter test

step "Pigeon output is up to date"
dart run pigeon --input pigeons/messages.dart
git -C "$root" diff --exit-code -- cohortwire/lib/src/messages.g.dart \
  cohortwire/ios/cohortwire/Sources/cohortwire/Messages.g.swift \
  cohortwire/android/src/main/kotlin/com/cohortwire/flutter/Messages.g.kt

cd "$example"

step "iOS: simulator build"
flutter build ios --simulator --no-codesign

simulator="$(xcrun simctl list devices available --json | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
ids = [d["udid"] for runtime, list_ in devices.items() if "iOS" in runtime for d in list_ if d["name"].startswith("iPhone")]
print(ids[-1] if ids else "")
')"
if [[ -z "$simulator" ]]; then
  echo "No iPhone simulator available." >&2
  exit 1
fi
# Boots the simulator if needed and waits until it is ready.
xcrun simctl bootstatus "$simulator" -b >/dev/null

step "iOS: integration test"
flutter test integration_test -d "$simulator"

step "iOS: Swift unit tests"
# Points the Flutter build phase back at the app after the integration test build.
flutter build ios --config-only --simulator --debug
xcodebuild test -quiet \
  -workspace ios/Runner.xcworkspace -scheme Runner \
  -destination "id=$simulator" -only-testing:RunnerTests

step "iOS: integration test in a CocoaPods app"
"$root/scripts/check-cocoapods.sh" "$simulator"

step "Android: debug build"
flutter build apk --debug

printf '\nCI passed\n'
