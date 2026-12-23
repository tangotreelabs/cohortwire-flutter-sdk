import 'dart:io';

import 'package:cohortwire/cohortwire.dart';
import 'package:cohortwire/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHostApi implements CohortwireHostApi {
  final calls = <(String, List<Object?>)>[];
  String? sdkVersion = '1.2.3';
  String? cohortwireId = 'b9a4f0de-0000-4000-8000-000000000001';
  bool disabled = false;
  Object? error;

  Future<T> _record<T>(String method, List<Object?> args, T result) async {
    calls.add((method, args));
    if (error case final error?) throw error;
    return result;
  }

  @override
  Future<void> configure(
    String apiKey,
    LogLevelMessage logLevel,
    String? customerUserId,
    String wrapperVersion,
  ) => _record('configure', [
    apiKey,
    logLevel,
    customerUserId,
    wrapperVersion,
  ], null);

  @override
  Future<void> sendEvent(
    String type,
    String? name,
    Map<String, Object?>? parameters,
  ) => _record('sendEvent', [type, name, parameters], null);

  @override
  Future<void> setCustomerUserId(String? customerUserId) =>
      _record('setCustomerUserId', [customerUserId], null);

  @override
  Future<String?> getCohortwireId() =>
      _record('getCohortwireId', [], cohortwireId);

  @override
  Future<bool> isSdkDisabled() => _record('isSdkDisabled', [], disabled);

  @override
  Future<String?> nativeSdkVersion() =>
      _record('nativeSdkVersion', [], sdkVersion);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeHostApi host;

  setUp(() {
    host = FakeHostApi();
    Cohortwire.hostApi = host;
  });

  // Records compare lists by identity, so calls are compared as plain lists.
  List<List<Object?>> calls() => [
    for (final (method, args) in host.calls) [method, ...args],
  ];

  // sendEvent and setCustomerUserId return before the channel call finishes.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('pluginVersion matches the pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(Cohortwire.pluginVersion, version);
  });

  test('the podspec matches the pubspec version and the iOS minimum', () {
    final podspec = File('ios/cohortwire.podspec').readAsStringSync();
    final package = File('ios/cohortwire/Package.swift').readAsStringSync();
    final minimum = RegExp(
      r'\.iOS\("([\d.]+)"\)',
    ).firstMatch(package)!.group(1);
    expect(podspec, contains("s.version = '${Cohortwire.pluginVersion}'"));
    expect(podspec, contains("s.platform = :ios, '$minimum'"));
  });

  test('EventType names match the iOS SDK', () {
    expect(EventType.values.map((type) => type.name), [
      'LOGIN',
      'SIGN_UP',
      'REGISTER',
      'PURCHASE',
      'ADD_TO_CART',
      'ADD_TO_WISHLIST',
      'INITIATE_CHECKOUT',
      'START_TRIAL',
      'SUBSCRIBE',
      'LEVEL_START',
      'LEVEL_COMPLETE',
      'TUTORIAL_COMPLETE',
      'SEARCH',
      'VIEW_ITEM',
      'VIEW_CONTENT',
      'SHARE',
      'CUSTOM',
    ]);
  });

  group('configure', () {
    test(
      'sends the key, the customer user id and the wrapper version',
      () async {
        await Cohortwire.configure(apiKey: 'key', customerUserId: 'user-1');
        expect(calls(), [
          [
            'configure',
            'key',
            LogLevelMessage.error,
            'user-1',
            'flutter-${Cohortwire.pluginVersion}',
          ],
        ]);
      },
    );

    test('maps every log level', () async {
      for (final level in LogLevel.values) {
        await Cohortwire.configure(apiKey: 'key', logLevel: level);
      }
      expect(host.calls.map((call) => call.$2[1]), [
        LogLevelMessage.off,
        LogLevelMessage.error,
        LogLevelMessage.info,
        LogLevelMessage.debug,
      ]);
    });
  });

  group('sendEvent', () {
    test('sends the type by name, the name and the parameters', () async {
      Cohortwire.sendEvent(
        EventType.CUSTOM,
        name: 'tapped',
        parameters: {'a': 1},
      );
      Cohortwire.sendEvent(EventType.SIGN_UP);
      await settle();
      expect(calls(), [
        [
          'sendEvent',
          'CUSTOM',
          'tapped',
          {'a': 1},
        ],
        ['sendEvent', 'SIGN_UP', null, null],
      ]);
    });

    test('keeps supported values, nested', () async {
      final parameters = <String, Object?>{
        'string': 'x',
        'int': 7,
        'double': 9.99,
        'bool': true,
        'null': null,
        'list': [
          1,
          'two',
          null,
          [3.5],
          {'k': false},
        ],
        'map': {
          'inner': {'deep': 'yes'},
        },
      };
      Cohortwire.sendEvent(EventType.PURCHASE, parameters: parameters);
      await settle();
      expect(host.calls.single.$2[2], parameters);
    });

    test('leaves out unsupported values and non-String keys', () async {
      Cohortwire.sendEvent(
        EventType.PURCHASE,
        parameters: {
          'when': DateTime(2026),
          'object': Object(),
          'kept': 'x',
          'list': [DateTime(2026), 1],
          'map': {1: 'numeric key', 'ok': 2, 'when': DateTime(2026)},
        },
      );
      await settle();
      expect(host.calls.single.$2[2], {
        'kept': 'x',
        'list': [1],
        'map': {'ok': 2},
      });
    });

    test('a map that contains itself does not throw', () async {
      final parameters = <String, Object?>{};
      parameters['self'] = parameters;
      Cohortwire.sendEvent(EventType.PURCHASE, parameters: parameters);
      await settle();
      expect(host.calls, isEmpty);
    });

    test('later changes to the parameters are not sent', () async {
      final parameters = <String, Object?>{'a': 1};
      Cohortwire.sendEvent(EventType.PURCHASE, parameters: parameters);
      parameters['a'] = 2;
      await settle();
      expect(host.calls.single.$2[2], {'a': 1});
    });

    test('sends typed data as a plain list', () async {
      Cohortwire.sendEvent(
        EventType.PURCHASE,
        parameters: {
          'bytes': Uint8List.fromList([1, 2, 3]),
        },
      );
      await settle();
      final bytes = (host.calls.single.$2[2]! as Map)['bytes'];
      expect(bytes, isNot(isA<Uint8List>()));
      expect(bytes, [1, 2, 3]);
    });
  });

  test('setCustomerUserId passes the id, and null to clear', () async {
    Cohortwire.setCustomerUserId('user-1');
    Cohortwire.setCustomerUserId(null);
    await settle();
    expect(calls(), [
      ['setCustomerUserId', 'user-1'],
      ['setCustomerUserId', null],
    ]);
  });

  test('getters return the native values', () async {
    expect(await Cohortwire.getCohortwireId(), host.cohortwireId);
    expect(await Cohortwire.isSdkDisabled(), isFalse);
    expect(await Cohortwire.nativeSdkVersion(), '1.2.3');
    host
      ..cohortwireId = null
      ..disabled = true
      ..sdkVersion = null;
    expect(await Cohortwire.getCohortwireId(), isNull);
    expect(await Cohortwire.isSdkDisabled(), isTrue);
    expect(await Cohortwire.nativeSdkVersion(), isNull);
  });

  for (final error in [
    PlatformException(code: 'channel-error'),
    MissingPluginException(),
    StateError('no binding'),
  ]) {
    test('channel failures never throw (${error.runtimeType})', () async {
      host.error = error;
      await Cohortwire.configure(apiKey: 'key');
      Cohortwire.sendEvent(EventType.LOGIN);
      Cohortwire.setCustomerUserId('user-1');
      await settle();
      expect(await Cohortwire.getCohortwireId(), isNull);
      expect(await Cohortwire.isSdkDisabled(), isTrue);
      expect(await Cohortwire.nativeSdkVersion(), isNull);
      expect(host.calls, hasLength(6));
    });
  }
}
