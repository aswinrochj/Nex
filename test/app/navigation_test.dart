import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  const tabs = {
    'Opportunities': 'No opportunities yet',
    'Calendar': 'Nothing planned',
    'Events': 'No events yet',
    'Analytics': 'No statistics yet',
    'Home': 'Nothing scheduled',
  };

  testWidgets('every bottom tab opens its screen', (tester) async {
    await pumpApp(tester);
    for (final MapEntry(key: label, value: content) in tabs.entries) {
      await openTab(tester, label);
      expect(find.text(content), findsOneWidget, reason: label);
    }
  });

  testWidgets('wide windows use a side rail', (tester) async {
    await pumpApp(tester, size: const Size(1000, 700));
    expect(find.byType(NavigationBar), findsNothing);
    for (final MapEntry(key: label, value: content) in tabs.entries) {
      await openTab(tester, label);
      expect(find.text(content), findsOneWidget, reason: label);
    }
  });

  testWidgets('interviews open from Opportunities and back returns there', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTab(tester, 'Opportunities');
    await tester.tap(find.byTooltip('Interviews'));
    await tester.pumpAndSettle();
    expect(find.text('No interviews yet'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No opportunities yet'), findsOneWidget);
  });
}
