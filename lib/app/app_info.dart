import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Branding and version details, read from the installed Android package.
///
/// The display name has a single source, `android/branding.properties`, so
/// Dart code must use [name] and never spell out a product name.
@immutable
class AppInfo {
  const AppInfo({
    required this.name,
    required this.version,
    required this.buildNumber,
  });

  final String name;
  final String version;
  final String buildNumber;

  String get versionLabel => '$version ($buildNumber)';
}

/// Overridden in `main` once the package details have been read.
final appInfoProvider = Provider<AppInfo>(
  (ref) => throw StateError('appInfoProvider must be overridden at startup'),
);
