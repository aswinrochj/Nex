import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Android settings that the in-app privacy statements rely on.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('release builds cannot request internet access', () {
    final internet = RegExp(
      r'<uses-permission[^>]*android\.permission\.INTERNET"[^>]*>',
    ).allMatches(manifest).map((match) => match.group(0));
    expect(internet, hasLength(1));
    expect(internet.single, contains('tools:node="remove"'));
  });

  test('cloud backup is disabled', () {
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('Android copies nothing to another phone', () {
    expect(manifest, contains('@xml/data_extraction_rules'));
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    expect(rules, isNot(contains('<include')));
    for (final part in ['cloud-backup', 'device-transfer']) {
      final section = rules.split('<$part>').last.split('</$part>').first;
      for (final domain in ['root', 'file', 'database', 'sharedpref']) {
        expect(section, contains('<exclude domain="$domain" />'));
      }
    }
  });

  test('SQLite is built with encryption', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      matches(RegExp(r'sqlite3:\s+source: sqlite3mc')),
    );
  });

  test('the app name comes from branding.properties', () {
    expect(manifest, contains(r'android:label="${appName}"'));
    final branding = File('android/branding.properties').readAsLinesSync();
    expect(branding, contains(matches(r'^appName=\S')));
    expect(branding, contains(matches(r'^applicationId=[a-z][\w.]+$')));
  });
}
