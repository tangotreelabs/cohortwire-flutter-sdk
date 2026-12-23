import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'event_type.dart';
import 'messages.g.dart';
import 'version.dart' as version;

/// The Cohortwire SDK for Flutter.
///
/// On iOS every call goes to the Cohortwire iOS SDK. Android is not supported
/// yet: calls do nothing there. No call throws.
abstract final class Cohortwire {
  /// This plugin's version.
  static const String pluginVersion = version.pluginVersion;

  @visibleForTesting
  static CohortwireHostApi hostApi = CohortwireHostApi();

  /// Starts the SDK. Call it once, early in `main()`, after
  /// `WidgetsFlutterBinding.ensureInitialized()`.
  ///
  /// Later calls are ignored. [logLevel] sets the native console output. A
  /// [customerUserId] passed here is set as with [setCustomerUserId].
  static Future<void> configure({
    required String apiKey,
    LogLevel logLevel = LogLevel.error,
    String? customerUserId,
  }) => _call(
    () => hostApi.configure(
      apiKey,
      LogLevelMessage.values.byName(logLevel.name),
      customerUserId,
      'flutter-$pluginVersion',
    ),
    null,
  );

  /// Reports an event. Returns at once; the native SDK keeps the event on the
  /// device until it is delivered.
  ///
  /// [name] is required for [EventType.CUSTOM]: 1 to 128 characters of A-Z,
  /// a-z, 0-9, - and _. It is ignored for other types. [parameters] take
  /// `null`, `bool`, `int`, `double`, `String`, lists and maps with `String`
  /// keys; other values are left out.
  static void sendEvent(
    EventType type, {
    String? name,
    Map<String, Object?>? parameters,
  }) {
    unawaited(
      _call(
        () => hostApi.sendEvent(
          type.name,
          name,
          parameters == null ? null : _supportedMap(parameters, ''),
        ),
        null,
      ),
    );
  }

  /// Sets the app's own id for the current user, kept across launches.
  /// `null` or blank clears it.
  static void setCustomerUserId(String? customerUserId) {
    unawaited(_call(() => hostApi.setCustomerUserId(customerUserId), null));
  }

  /// The id of this install, a lowercase UUID. Works before [configure].
  /// `null` on Android, or when the native SDK can't read it yet.
  static Future<String?> getCohortwireId() =>
      _call(() => hostApi.getCohortwireId(), null);

  /// True when the server has switched the SDK off or rejected the API key,
  /// and always on Android.
  static Future<bool> isSdkDisabled() =>
      _call(() => hostApi.isSdkDisabled(), true);

  /// The version of the native Cohortwire SDK in use, or null where there is
  /// none (Android).
  static Future<String?> nativeSdkVersion() =>
      _call(() => hostApi.nativeSdkVersion(), null);

  // The message codec carries only these types; anything else would make the
  // channel throw, so it is left out here and the event is still sent.
  static Map<String, Object?> _supportedMap(
    Map<Object?, Object?> map,
    String path,
  ) {
    final result = <String, Object?>{};
    map.forEach((key, value) {
      if (key is! String) {
        _debugLog(
          'parameter key $key at ${path.isEmpty ? 'top level' : path} is not a String; left out',
        );
        return;
      }
      final keyPath = path.isEmpty ? key : '$path.$key';
      final (supported, converted) = _supportedValue(value, keyPath);
      if (supported) result[key] = converted;
    });
    return result;
  }

  static (bool, Object?) _supportedValue(Object? value, String path) {
    if (value == null ||
        value is bool ||
        value is int ||
        value is double ||
        value is String) {
      return (true, value);
    }
    if (value is List) {
      // A plain list, so typed data such as Uint8List crosses as numbers.
      final result = <Object?>[];
      for (var i = 0; i < value.length; i++) {
        final (supported, converted) = _supportedValue(value[i], '$path[$i]');
        if (supported) result.add(converted);
      }
      return (true, result);
    }
    if (value is Map) {
      return (true, _supportedMap(value, path));
    }
    _debugLog('parameter $path is a ${value.runtimeType}; left out');
    return (false, null);
  }

  // Calls never throw into the app: any failure is logged in debug builds and
  // the fallback value is returned. That includes an Error, such as the stack
  // overflow from a parameter map that contains itself.
  static Future<T> _call<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on PlatformException catch (error) {
      _debugLog(error.message ?? error.code);
    } on MissingPluginException catch (error) {
      _debugLog(error.message ?? 'missing plugin');
    } catch (error) {
      _debugLog('$error');
    }
    return fallback;
  }

  static void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('Cohortwire: $message');
    }
  }
}
