# Changelog

## 0.2.3 (2026-12-28)

- Uses the Cohortwire iOS SDK 0.3.1, which writes fewer and shorter log messages, mainly at `LogLevel.debug`.
- The integration guide and the example app use `LogLevel.info` to check an integration.
- No changes to the API or its behaviour.

## 0.2.2 (2026-12-23)

- Available on pub.dev: install with `cohortwire: ^0.2.2`. Apps that use the git dependency keep working, and can switch to this.
- No changes to the API or its behaviour.
- Uses the Cohortwire iOS SDK 0.3.0, as before.

## 0.2.1 (2026-12-23)

- Install over HTTPS: no GitHub account or SSH key is needed, also on CI machines. Apps that use the `git@github.com:` URL should change it to the one in the README.
- Fixed: `sendEvent` threw when a parameter map contained itself, and calls made before `WidgetsFlutterBinding.ensureInitialized()` threw. They are now logged in debug builds and have no other effect.
- Uses the Cohortwire iOS SDK 0.3.0, as before.

## 0.2.0 (2026-12-22)

- iOS: apps that use CocoaPods can use the plugin too. Swift Package Manager no longer has to be turned on.
- Uses the Cohortwire iOS SDK 0.3.0, as before. For CocoaPods apps it is bundled with the plugin.

## 0.1.0 (2026-12-22)

- `Cohortwire.configure`, `sendEvent` with predefined event types and `CUSTOM` events, `setCustomerUserId`, `getCohortwireId`, `isSdkDisabled`, `nativeSdkVersion`, `pluginVersion`
- Uses the Cohortwire iOS SDK 0.3.0.
- Android: calls do nothing yet.
- `doc/integration-guide.md`: a step-by-step guide for AI coding agents that add the plugin to an app, with prompts in the README.
