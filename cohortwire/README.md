# Cohortwire for Flutter

The Flutter plugin for the [Cohortwire](https://cohortwire.com) SDK. On iOS it calls the Cohortwire iOS SDK; Android is not supported yet, and calls do nothing there.

## Requirements

- Flutter 3.44.8 or later, with Swift Package Manager turned on for your app
- iOS 15 or later, Xcode 27 or later
- Android minSdk 24 or later, if your app has an Android build
- A Cohortwire API key for your app

## Integrate with an AI coding agent

[doc/integration-guide.md](doc/integration-guide.md) walks an AI coding agent, such as Claude Code or Cursor, through adding the plugin to your app: checks, setup, the customer user id, an event plan for you to approve, and a report at the end. Paste this prompt into the agent, in your app's folder:

```text
Add the Cohortwire Flutter plugin to this Flutter app.
1. Add this dependency to pubspec.yaml, then run `flutter pub get`:
     cohortwire:
       git:
         url: git@github.com:tangotreelabs/cohortwire-flutter-sdk.git
         ref: v0.1.0
         path: cohortwire
   If `flutter pub get` fails, stop and show me the error.
2. Find the `cohortwire` package's folder: its `rootUri` in `.dart_tool/package_config.json`.
3. Read `doc/integration-guide.md` in that folder, and follow it step by step.
   Stop where it says to stop, and ask me before you add any event.
```

To review an existing integration without changing it:

```text
Review this app's Cohortwire integration. Find the `cohortwire` package's folder (its `rootUri` in
`.dart_tool/package_config.json`), read `doc/integration-guide.md` there, and check the app against
it, including the "Before you finish" list. Change nothing; list each problem with its file and line.
```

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

## Configure

Call `configure` once, early in `main()`:

```dart
import 'package:cohortwire/cohortwire.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Cohortwire.configure(apiKey: 'YOUR_API_KEY');
  runApp(const MyApp());
}
```

Don't also configure the SDK natively in your `AppDelegate`; call it from Dart only. Later calls to `configure`, for example after a hot restart, are ignored. `logLevel` sets the native console output (default `LogLevel.error`).

## Customer user id

Set your own id for the signed-in user, so events can be matched to your users. It is kept across launches; pass `null` to clear it when the user signs out.

```dart
Cohortwire.setCustomerUserId('user-1234');
```

If you know the id at launch, pass it to `configure(apiKey: …, customerUserId: …)` instead.

## Events

```dart
Cohortwire.sendEvent(EventType.PURCHASE, parameters: {'product_id': 'pro_yearly', 'price': 49.99, 'currency': 'USD'});
Cohortwire.sendEvent(EventType.CUSTOM, name: 'onboarding_skipped');
```

`EventType` lists the predefined events. For anything else use `EventType.CUSTOM` with a `name` of 1 to 128 characters from `A-Z`, `a-z`, `0-9`, `-` and `_`. `parameters` take strings, numbers, booleans, lists and maps with `String` keys; other values, such as a `DateTime`, are left out. Events are kept on the device until they are delivered, also across launches and while offline.

`sendEvent` and `setCustomerUserId` return at once, and no call throws.

## Other calls

- `Cohortwire.getCohortwireId()`: the id of this install, a lowercase UUID. Works before `configure`.
- `Cohortwire.isSdkDisabled()`: true when Cohortwire has switched the SDK off or rejected the API key.
- `Cohortwire.nativeSdkVersion()` and `Cohortwire.pluginVersion`.

## Android

Android is not supported yet. The plugin builds on Android, and every call does nothing there: `getCohortwireId()` returns `null` and `isSdkDisabled()` returns `true`. You can call the plugin from shared code without a platform check.

## Support

[support@tangotreelabs.com](mailto:support@tangotreelabs.com)

## License

See [LICENSE](LICENSE).
