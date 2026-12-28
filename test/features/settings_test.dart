import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  ThemeMode? themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

  Future<void> openSettings(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('theme starts light and can be changed', (tester) async {
    await openSettings(tester);
    expect(themeMode(tester), ThemeMode.light);
    for (final (label, mode) in [
      ('Dark', ThemeMode.dark),
      ('System', ThemeMode.system),
      ('Light', ThemeMode.light),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(themeMode(tester), mode);
    }
  });

  testWidgets('shows the configured name and version', (tester) async {
    await openSettings(tester);
    await tester.scrollUntilVisible(
      find.text(testAppInfo.name),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(testAppInfo.name), findsOneWidget);
    expect(find.text('Version 1.2.3 (4)'), findsOneWidget);
  });

  testWidgets('a name appears in the greeting and can be removed', (
    tester,
  ) async {
    await openSettings(tester);
    await tapText(tester, 'Your name');
    await tester.enterText(find.byType(TextField), '  Asha ');
    await tapText(tester, 'Save');
    expect(find.text('Asha'), findsOneWidget);
    await goBack(tester);
    expect(find.text('Good morning, Asha'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Your name');
    await tester.enterText(find.byType(TextField), '');
    await tapText(tester, 'Save');
    await goBack(tester);
    expect(find.text('Good morning'), findsOneWidget);
  });

  testWidgets('opens privacy information', (tester) async {
    await openSettings(tester);
    await tapText(tester, 'Privacy and security');
    expect(find.text('Works offline'), findsOneWidget);
  });
}
