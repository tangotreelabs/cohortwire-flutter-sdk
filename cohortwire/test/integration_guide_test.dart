import 'dart:io';

import 'package:cohortwire/cohortwire.dart';
import 'package:flutter_test/flutter_test.dart';

// Agents follow the guide and the README literally, so every name, version and
// minimum they state has to match the code of this release.
void main() {
  final guide = File('doc/integration-guide.md').readAsStringSync();
  final readme = File('README.md').readAsStringSync();
  final docs = {'doc/integration-guide.md': guide, 'README.md': readme};

  Set<String> matches(String pattern, String text) => {
    for (final match in RegExp(pattern, multiLine: true).allMatches(text))
      match.group(1)!,
  };

  String single(String pattern, String path) {
    final found = matches(pattern, File(path).readAsStringSync());
    expect(found, hasLength(1), reason: '$pattern in $path');
    return found.single;
  }

  test('the guide names every EventType, and only those', () {
    expect(
      matches(r'EventType\.(\w+)', guide),
      EventType.values.map((type) => type.name).toSet(),
    );
  });

  test('the docs name only existing EventType and LogLevel values', () {
    final names = {
      for (final type in EventType.values) 'EventType.${type.name}',
      for (final level in LogLevel.values) 'LogLevel.${level.name}',
    };
    docs.forEach((path, text) {
      expect(
        matches(r'\b((?:EventType|LogLevel)\.\w+)', text).difference(names),
        isEmpty,
        reason: path,
      );
    });
  });

  test('the docs call only the public Cohortwire API', () {
    final source = File('lib/src/cohortwire.dart').readAsStringSync();
    final api = matches(r'^  static (?:const )?[\w<>?]+ (\w+)\b', source)
      ..removeWhere((name) => name.startsWith('_') || name == 'hostApi');
    expect(api, contains('configure'));
    docs.forEach((path, text) {
      expect(
        matches(r'\bCohortwire\.(\w+)', text).difference(api),
        isEmpty,
        reason: path,
      );
    });
  });

  test('the docs pin this release', () {
    docs.forEach((path, text) {
      expect(matches(r'ref: ([^\s`;]+)', text), {
        'v${Cohortwire.pluginVersion}',
      }, reason: path);
    });
  });

  // An SSH URL needs a GitHub key even for a public repository, which CI machines often lack.
  test('the docs install over HTTPS', () {
    docs.forEach((path, text) {
      expect(matches(r'url: (\S+)', text), {
        'https://github.com/tangotreelabs/cohortwire-flutter-sdk.git',
      }, reason: path);
      expect(text, isNot(contains('git@')), reason: path);
    });
  });

  test('the guide states the minimums the package declares', () {
    final flutter = single(r'^  flutter: ">=([\d.]+)"', 'pubspec.yaml');
    final ios = single(r'\.iOS\("([\d.]+)"\)', 'ios/cohortwire/Package.swift');
    final minSdk = single(r'minSdk = (\d+)', 'android/build.gradle.kts');
    expect(guide, contains('Flutter $flutter or later'));
    expect(guide, contains('iOS $ios or later'));
    expect(guide, contains('minSdk $minSdk or later'));
    expect(readme, contains('Flutter $flutter or later'));
    expect(readme, contains('minSdk $minSdk or later'));
  });
}
