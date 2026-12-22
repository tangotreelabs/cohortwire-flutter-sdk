import 'dart:io';

import 'package:cohortwire/cohortwire.dart';
import 'package:cohortwire/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHostApi implements CohortwireHostApi {
  String? sdkVersion = '1.2.3';
  Object? error;

  @override
  Future<String?> nativeSdkVersion() async {
    if (error case final error?) throw error;
    return sdkVersion;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeHostApi host;

  setUp(() {
    host = FakeHostApi();
    Cohortwire.hostApi = host;
  });

  test('pluginVersion matches the pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(Cohortwire.pluginVersion, version);
  });

  test('nativeSdkVersion returns the native value', () async {
    expect(await Cohortwire.nativeSdkVersion(), '1.2.3');
    host.sdkVersion = null;
    expect(await Cohortwire.nativeSdkVersion(), isNull);
  });

  test('nativeSdkVersion returns null when the channel fails', () async {
    host.error = PlatformException(code: 'channel-error');
    expect(await Cohortwire.nativeSdkVersion(), isNull);
    host.error = MissingPluginException();
    expect(await Cohortwire.nativeSdkVersion(), isNull);
  });
}
