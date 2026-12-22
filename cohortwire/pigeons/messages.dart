// The one definition of the channel between Dart and the native plugin code.
// After a change, regenerate with: dart run pigeon --input pigeons/messages.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    dartPackageName: 'cohortwire',
    swiftOut: 'ios/cohortwire/Sources/cohortwire/Messages.g.swift',
    kotlinOut: 'android/src/main/kotlin/com/cohortwire/flutter/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.cohortwire.flutter'),
  ),
)
enum LogLevelMessage { off, error, info, debug }

@HostApi()
abstract class CohortwireHostApi {
  void configure(
    String apiKey,
    LogLevelMessage logLevel,
    String? customerUserId,
    String wrapperVersion,
  );

  // The event type travels by name so that both sides stay in step with the
  // native SDK's own list.
  void sendEvent(String type, String? name, Map<String, Object?>? parameters);

  void setCustomerUserId(String? customerUserId);

  String? getCohortwireId();

  bool isSdkDisabled();

  String? nativeSdkVersion();
}
