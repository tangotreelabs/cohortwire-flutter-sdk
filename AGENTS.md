# Instructions for AI agents

This repository is the Cohortwire Flutter plugin. The Dart package lives in `cohortwire/`; the repository root holds only repo files (this file, `README.md`, `LICENSE`, `scripts/`).

## What the plugin is

- A thin wrapper. Every call goes to the native Cohortwire SDK; the plugin holds no SDK logic: no queueing, identity, validation, retries or network calls. If a behaviour needs changing, it changes in the native SDK, not here.
- iOS: `cohortwire/ios/cohortwire/Package.swift` depends on `https://github.com/tangotreelabs/ios-cohortwire-sdk` with an **exact** version.
- iOS apps on CocoaPods use `cohortwire/ios/cohortwire.podspec`, which compiles the same Swift files and bundles that same SDK release in `cohortwire/ios/Frameworks/`. Never edit that folder by hand; `scripts/vendor-ios-sdk.sh` writes it.
- The iOS glue imports `@_spi(CohortwireInternal) CohortwireSDK` only to pass `wrapperVersion` to `configure`. Use no other SPI.
- Android: every call does nothing until a Cohortwire Android SDK exists. `getCohortwireId` returns `null`, `isSdkDisabled` returns `true`.
- The Dart API mirrors the public API of the pinned iOS SDK version. Dart calls never throw into the app.

## Channel

- `cohortwire/pigeons/messages.dart` is the only definition of the Dart ↔ native channel.
- After changing it, regenerate from `cohortwire/`: `dart run pigeon --input pigeons/messages.dart`. Never edit `*.g.dart`, `Messages.g.swift` or `Messages.g.kt` by hand; `scripts/ci.sh` fails if they differ from a fresh run.

## Versions

- `pluginVersion` in `cohortwire/lib/src/version.dart` equals `version` in `cohortwire/pubspec.yaml` and in `cohortwire/ios/cohortwire.podspec`; a test checks it.
- The plugin sends `flutter-<pluginVersion>` as its wrapper version.
- Releases are tags `vX.Y.Z` on `main`. Each release's `CHANGELOG.md` entry names the pinned iOS SDK version. Moving to another iOS SDK version is a plugin release: change the pin in `Package.swift`, run `scripts/vendor-ios-sdk.sh`, and update `pinnedIosSdkVersion` in `cohortwire/example/integration_test/plugin_test.dart`.
- After the tag is pushed, a maintainer publishes it to pub.dev from a clean checkout of the tag: `dart pub publish` in `cohortwire/`. A published version can't be replaced; fix it with a new version.
- Lowest supported Flutter version: 3.44.8 (`environment.flutter`).

## Identifiers

- Android namespace and Kotlin package: `com.cohortwire.flutter`.
- Example app: `com.cohortwire.flutter.example` on both platforms.

## Customer-facing content

Everything in this repository is written for customers, from the first commit: code, comments, tests, docs, CI files and commit messages.

- Never add API keys or anything else not meant for customers.
- Describe the native SDK only as its public documentation does.
- The example app reads its API key from `--dart-define=COHORTWIRE_API_KEY=…`; never commit a key.
- Code comments say why, not what.

## Checks

Run `scripts/ci.sh` before every push. The repository has no CI workflow; do not add one. The script checks: license match, no API keys, `dart format`, `flutter analyze`, `flutter test`, the Pigeon output check, a pub.dev publish dry run, the iOS simulator build, Swift unit tests (`RunnerTests`), the iOS integration test, the bundled iOS SDK against its release, the integration test in a new CocoaPods app (`scripts/check-cocoapods.sh`) and the Android debug build. It needs a Mac with Flutter 3.44.8, Xcode 27, CocoaPods, an iPhone simulator and the Android SDK.

`LICENSE` at the root and `cohortwire/LICENSE` must stay identical.
