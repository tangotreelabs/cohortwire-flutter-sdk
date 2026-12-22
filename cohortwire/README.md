# Cohortwire for Flutter

The Flutter plugin for the [Cohortwire](https://cohortwire.com) SDK. On iOS it calls the Cohortwire iOS SDK; Android is not supported yet, and calls do nothing there.

## Requirements

- Flutter 3.44.8 or later, with Swift Package Manager turned on for your app
- iOS 15 or later, Xcode 27 or later
- A Cohortwire API key for your app

## Installation

Add the plugin to your app's `pubspec.yaml`:

```yaml
dependencies:
  cohortwire:
    git:
      url: git@github.com:tangotreelabs/cohortwire-flutter-sdk.git
      ref: v0.1.0
      path: cohortwire
```

Turn on Swift Package Manager for your app, also in `pubspec.yaml`:

```yaml
flutter:
  config:
    enable-swift-package-manager: true
```

The plugin brings in the Cohortwire iOS SDK through Swift Package Manager; it does not support CocoaPods.

## Support

[support@tangotreelabs.com](mailto:support@tangotreelabs.com)

## License

See [LICENSE](LICENSE).
