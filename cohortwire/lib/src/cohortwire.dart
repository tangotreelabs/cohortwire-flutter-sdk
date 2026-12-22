import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'messages.g.dart';
import 'version.dart' as version;

/// The Cohortwire SDK for Flutter.
///
/// On iOS every call goes to the Cohortwire iOS SDK. Android is not supported
/// yet: calls do nothing there.
abstract final class Cohortwire {
  /// This plugin's version.
  static const String pluginVersion = version.pluginVersion;

  @visibleForTesting
  static CohortwireHostApi hostApi = CohortwireHostApi();

  /// The version of the native Cohortwire SDK in use, or null where there is
  /// none (Android).
  static Future<String?> nativeSdkVersion() =>
      _call(() => hostApi.nativeSdkVersion(), null);

  // Calls never throw into the app: a channel failure is logged in debug
  // builds and the fallback value is returned.
  static Future<T> _call<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on PlatformException catch (error) {
      _debugLog(error.message ?? error.code);
    } on MissingPluginException catch (error) {
      _debugLog(error.message ?? 'missing plugin');
    }
    return fallback;
  }

  static void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('Cohortwire: $message');
    }
  }
}
