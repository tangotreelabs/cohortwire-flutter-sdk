# Cohortwire Flutter integration guide for AI coding agents

This guide is for an AI coding agent, such as Claude Code or Cursor, that adds the Cohortwire Flutter plugin to an existing Flutter app. A developer can follow it the same way.

Work through the steps in order. Where a step says **Stop**, stop and tell the person why, and wait for their answer. Don't work around it. When you are done, give the person the report described in [step 8](#8-report-to-the-person).

## What the plugin does

- On iOS, the plugin calls the Cohortwire iOS SDK. It sends the app's events to Cohortwire and keeps them on the device until they are delivered, including across launches and while offline.
- The SDK records installs and app opens by itself. `EventType` has no type for them, so don't send them yourself, not even as `CUSTOM` events.
- On Android the plugin builds, but every call does nothing yet: `getCohortwireId()` returns `null` and `isSdkDisabled()` returns `true`. You can call it from shared Dart code without a platform check.
- No call throws, and `sendEvent` and `setCustomerUserId` return at once. Don't wrap calls in `try`/`catch` or in platform checks.

## API at a glance

| Call | Use |
|---|---|
| `await Cohortwire.configure(apiKey: …, logLevel: …, customerUserId: …)` | Once, in `main()` before `runApp` |
| `Cohortwire.sendEvent(type, name: …, parameters: {…})` | When the user completes an action worth measuring |
| `Cohortwire.setCustomerUserId(id)` | On sign-in and session restore; `null` on sign-out |
| `Cohortwire.getCohortwireId()` | The id of this install, a lowercase UUID |
| `Cohortwire.isSdkDisabled()` | `true` when Cohortwire has switched the SDK off or rejected the API key |
| `Cohortwire.nativeSdkVersion()`, `Cohortwire.pluginVersion` | Versions, for logs and support |

`LogLevel` is `LogLevel.off`, `LogLevel.error` (the default), `LogLevel.info` or `LogLevel.debug`. It only changes what the native SDK prints to the console.

## 1. Check the app before you edit anything

Run these checks and note the results for your report. Change nothing yet.

1. **Flutter version.** Run `flutter --version`. The plugin needs Flutter 3.44.8 or later. **Stop** if it is older: upgrading Flutter is the person's decision.
2. **Platforms.** Note whether the app has an `ios/` folder and an `android/` folder. **Stop** if there is no `ios/` folder: the plugin only sends events on iOS.
3. **iOS deployment target.** Find `IPHONEOS_DEPLOYMENT_TARGET` in `ios/Runner.xcodeproj/project.pbxproj`, and `platform :ios` in `ios/Podfile` if there is a Podfile. The plugin needs iOS 15.0 or later. If the app targets an older iOS, **stop** and ask whether to raise it to 15.0, because users on older iOS versions would no longer get app updates.
4. **Android minSdk** (only if there is an `android/` folder). Find `minSdk` (or `minSdkVersion`) in `android/app/build.gradle` or `android/app/build.gradle.kts`; `flutter.minSdkVersion` means Flutter's default. The plugin needs minSdk 24 or later. If the app sets a lower value, **stop** and ask whether to raise it.
5. **Existing Cohortwire setup.** Search the whole app, including `ios/`, for `Cohortwire` and `CohortwireSDK`. If the SDK is already configured in native code (for example in `AppDelegate.swift`) or added as a Swift package or a pod, **stop** and tell the person: the app must configure Cohortwire from Dart only, so the native setup has to be removed first.
6. **How the app is built.** Note:
   - flavors or several entry points (`main_dev.dart`, `main_prod.dart`, …);
   - how the app reads configuration: `--dart-define`, `--dart-define-from-file`, an env package, a generated config class, or per-flavor files;
   - where sign-in, sign-out and session restore happen;
   - whether the app has an analytics service that sends events to other tools;
   - how purchases are made (`in_app_purchase`, `purchases_flutter`, a custom store layer);
   - background entry points, such as push-message or background-task handlers marked `@pragma('vm:entry-point')`.

## 2. Ask the person

Ask these together, in one message:

1. **API keys.** The app's Cohortwire **dev key** and **live key**, from the Cohortwire console. Never make up a key. Events sent with a dev key show only on the console's Live events page with "Show test data" turned on, and are left out of reports. Events sent with a live key are counted in reports.
2. **Which builds get which key.** Suggest: the dev key for debug and internal builds, and the live key for App Store and TestFlight builds.
3. **Customer user id.** Which id identifies the signed-in user. It must be the app's own stable user id, not an email address, phone number or name.
4. **Events.** Whether the person already has a list of events to send. If not, you will propose one in [step 6](#6-plan-the-events).

## 3. Add the plugin

1. Add the dependency to the app's `pubspec.yaml`:

   ```yaml
   dependencies:
     cohortwire:
       git:
         url: https://github.com/tangotreelabs/cohortwire-flutter-sdk.git
         ref: v0.2.1
         path: cohortwire
   ```

   Keep this exact `ref`. It is the version this guide describes.

2. Leave the app's iOS dependency setup as it is. The plugin works with Swift Package Manager and with CocoaPods, and brings in the Cohortwire iOS SDK either way. Don't turn Swift Package Manager on or off, don't remove the `Podfile` or any pod, and don't add `CohortwireSDK` to the `Podfile` or to Xcode yourself.

3. If the person agreed to raise the iOS deployment target in step 1, set `IPHONEOS_DEPLOYMENT_TARGET = 15.0` for every build configuration of the Runner target in `project.pbxproj`, and `platform :ios, '15.0'` in the `Podfile` if there is one. Raise Android `minSdk` to 24 only if the person agreed.

4. Run `flutter pub get`. The repository is public, so no GitHub account, SSH key or token is needed. If fetching the git dependency fails, check the `url` and `ref` above and that the machine can reach github.com. If it still fails, **stop** and show the person the error.

5. Run `flutter build ios --simulator --no-codesign`. Keep the changes Flutter makes in `ios/` during this build: with CocoaPods, `cohortwire` is added to `ios/Podfile.lock`; with Swift Package Manager, the first build may add a Swift package to `ios/Runner.xcodeproj`. If Flutter says it could not change the Xcode project, **stop** and show the person its message.

Don't change anything in `android/` beyond what the person agreed to.

## 4. Configure in `main()`

Call `configure` once, in `main()`, after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`. If the app has several entry points (for example one per flavor), configure in each one that starts the app's UI.

Read the key the way the app reads its other configuration (step 1.6). If the app has no configuration mechanism, use `--dart-define`:

```dart
import 'package:cohortwire/cohortwire.dart';
import 'package:flutter/widgets.dart';

const cohortwireApiKey = String.fromEnvironment('COHORTWIRE_API_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (cohortwireApiKey.isNotEmpty) {
    await Cohortwire.configure(apiKey: cohortwireApiKey);
  }
  runApp(const MyApp());
}
```

The app is then built with `--dart-define=COHORTWIRE_API_KEY=<key>`.

Rules:

- Don't commit a key unless the person asks you to. Don't put a key in Dart source.
- With a `--dart-define` key, a build without the define sends nothing. List in your report every build command and CI job that must pass the key, and which key each one gets.
- Keep `configure` early. If `main()` already awaits other setup (for example Firebase), configure Cohortwire right after `WidgetsFlutterBinding.ensureInitialized()`, before slow work, and don't wait for the network or for sign-in first.
- If the signed-in user's id is already known in `main()` (for example read from local storage), pass it as `customerUserId:` to `configure`.
- Don't call `configure` from background entry points (push-message handlers, background tasks) or other isolates. Call it only where the app's UI starts.
- Later calls to `configure`, for example after a hot restart, are ignored. That is expected.
- Leave `logLevel` at its default. Use `LogLevel.debug` only while you check your work, and remove it before you finish.

## 5. Set the customer user id

The id is kept across launches, so call `setCustomerUserId` when it changes:

- After sign-in or sign-up succeeds, with the app's user id: `Cohortwire.setCustomerUserId(user.id);`
- When a saved session is restored at launch, if the id was not passed to `configure`.
- On sign-out or account deletion: `Cohortwire.setCustomerUserId(null);`

If the app has an auth state stream (for example Firebase Auth's `authStateChanges()`), one listener can cover all three cases.

## 6. Plan the events

Propose an event plan to the person and **wait for their approval** before you add any `sendEvent` call. Present it as a table: event, `EventType`, the file and handler where it is sent, and its parameters.

Send an event at the point where the action **succeeded**, for example after the server confirms a sign-up or the store confirms a purchase, not when a button is tapped. Never send events from a widget's `build` method or from code that reruns on rebuild.

| `EventType` | Send when |
|---|---|
| `EventType.SIGN_UP` | An account is created |
| `EventType.REGISTER` | A registration that isn't account creation, if the app has one; otherwise don't use it |
| `EventType.LOGIN` | The user signs in to an existing account (not on session restore) |
| `EventType.START_TRIAL` | A free trial starts |
| `EventType.SUBSCRIBE` | A paid subscription starts (not on renewals the app sees later) |
| `EventType.PURCHASE` | A one-off purchase completes |
| `EventType.INITIATE_CHECKOUT` | The user starts checkout or opens the paywall's purchase sheet |
| `EventType.ADD_TO_CART` | An item is added to a cart |
| `EventType.ADD_TO_WISHLIST` | An item is saved to a wishlist or favourites |
| `EventType.VIEW_ITEM` | A product or item detail screen opens |
| `EventType.VIEW_CONTENT` | A key piece of content opens, such as an article, lesson or video |
| `EventType.SEARCH` | The user runs a search |
| `EventType.SHARE` | The user shares content |
| `EventType.TUTORIAL_COMPLETE` | Onboarding or the tutorial is finished |
| `EventType.LEVEL_START` | A game level starts |
| `EventType.LEVEL_COMPLETE` | A game level is completed |
| `EventType.CUSTOM` | Anything else; needs a `name` |

Guidance for the plan:

- Start small: the steps that matter for the app's business (sign-up, onboarding finished, trial, subscription or purchase), then a few key actions. Don't send an event for every screen or tap.
- Purchases: send once per completed transaction. With `in_app_purchase`, send on `PurchaseStatus.purchased` after the app has verified and delivered the purchase, not on `PurchaseStatus.restored` or `PurchaseStatus.pending`. With `purchases_flutter`, send after the purchase call returns without an error, not after a restore.
- `CUSTOM` names: 1 to 128 characters from `A-Z`, `a-z`, `0-9`, `-` and `_`, for example `onboarding_skipped`. Use one style (`snake_case`) and fixed names; never build a name from user data.
- Parameters: a flat map with `snake_case` keys and string, number or boolean values. Lists and maps with `String` keys also work; other values, such as a `DateTime`, are left out, so convert them first (for example `toIso8601String()`).
- For purchases, trials and subscriptions, send at least `product_id`, `price` (a number) and `currency` (an ISO 4217 code such as `USD`), taken from the store's product details:

  ```dart
  Cohortwire.sendEvent(EventType.PURCHASE, parameters: {
    'product_id': product.id,
    'price': product.rawPrice,
    'currency': product.currencyCode,
  });
  ```

- No personal data in event names or parameters: no email addresses, phone numbers, names, addresses or precise locations. Don't send text the user typed, such as a search query or a message, unless the person agrees.

## 7. Add the calls and check your work

1. If the app has an analytics service that sends events to other tools, add Cohortwire there, mapping the app's existing events to the approved plan. Otherwise call `Cohortwire.sendEvent` directly at each place in the plan. Don't add a new abstraction just for Cohortwire.
2. App tests need no change: without the native side, calls do nothing and don't throw. Don't mock the plugin unless a test checks that an event is sent.
3. Run these, and fix what you caused:
   - `flutter pub get`
   - `flutter analyze`
   - `flutter test`, if the app has tests
   - `flutter build ios --simulator --no-codesign`
   - `flutter build apk --debug`, if the app has an `android/` folder (flavored apps need `--flavor <name>`)
4. If you can run the app on an iOS simulator, run it with the dev key and `logLevel: LogLevel.debug`, sign in, and trigger a planned event. Check that `await Cohortwire.isSdkDisabled()` is `false` and that the console output shows no Cohortwire errors. Remove the debug log level afterwards.
5. The person checks the result in the Cohortwire console: on the Live events page, with "Show test data" on, the app's events appear within a minute of being sent. Events sent with a live key appear in the reports after the next hourly refresh.

## 8. Report to the person

Finish with a report that has:

1. **Checks** from step 1: Flutter version, iOS deployment target, Android minSdk, and anything you changed with the person's agreement.
2. **Files changed**, one line each.
3. **Keys:** how the key reaches the app, and every build command or CI job that must pass it, with the key it gets.
4. **Customer user id:** where it is set and cleared.
5. **Events:** the approved plan, with the file and line of each `sendEvent` call.
6. **Check results:** each command from step 7 and whether it passed.
7. **To check by hand:** run a debug build with the dev key, open the Live events page with "Show test data" on, and confirm the events and the customer user id.
8. **Open questions**, if any.

## Troubleshooting

| Problem | What to do |
|---|---|
| `flutter pub get` can't fetch `cohortwire-flutter-sdk` | Use the `https://` URL and the `ref` from step 3; no GitHub account is needed. If it still fails, the machine can't reach github.com. Ask the person. |
| `flutter pub get` says the Flutter SDK version is too old | Flutter 3.44.8 or later is needed. Ask the person to upgrade. |
| iOS build: the package requires a minimum platform version of 15.0 | Raise the iOS deployment target to 15.0 (step 3), with the person's agreement. |
| `pod install`: `cohortwire` requires a higher minimum deployment target | Set `platform :ios, '15.0'` in `ios/Podfile` (step 3), with the person's agreement. |
| iOS build: `IPHONEOS_DEPLOYMENT_TARGET` of a pod is outside the supported range | A pod asks for an iOS version that the installed Xcode no longer builds for. In the `Podfile`'s `post_install`, after `flutter_additional_ios_build_settings(target)`, set `IPHONEOS_DEPLOYMENT_TARGET` to the app's own target for each of `target.build_configurations`. |
| iOS build: `No such module 'CohortwireSDK'` | Run `flutter clean`, then `flutter pub get`, and build again. |
| Android build fails on `minSdk` | Raise `minSdk` to 24, with the person's agreement. |
| No events on the Live events page | Check that the build passed the key, that `configure` runs before the event, and that "Show test data" is on for a dev key. Run with `LogLevel.debug` and read the console output. |
| `isSdkDisabled()` is `true` on iOS | The key is wrong or was revoked, or Cohortwire has switched the SDK off for the app. Check the key with the person. |
| Events from Android | None are sent; Android is not supported yet. |

## Before you finish

- [ ] Flutter 3.44.8 or later; iOS deployment target 15.0 or later; Android minSdk 24 or later if there is an `android/` folder
- [ ] `cohortwire` git dependency at `ref: v0.2.1`; the app's Swift Package Manager or CocoaPods setup unchanged
- [ ] No native Cohortwire setup in `ios/`
- [ ] `configure` once in each UI entry point, before `runApp`; never in background handlers
- [ ] No key in Dart source or committed files, unless the person asked for it
- [ ] Customer user id set on sign-in and session restore, cleared on sign-out
- [ ] Only events from the approved plan, sent after the action succeeded
- [ ] No personal data in event names or parameters
- [ ] `LogLevel.debug` removed
- [ ] Analyze, tests, iOS build and Android build pass
- [ ] Report given to the person
