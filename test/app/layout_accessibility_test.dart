import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  const tabs = ['Home', 'Opportunities', 'Calendar', 'Events', 'Analytics'];

  // An overflow is reported as an exception, which fails the test.
  const windows = {
    'small phone': Size(320, 568),
    'phone': Size(360, 740),
    'landscape phone': Size(740, 360),
    'tablet': Size(1280, 800),
  };
  for (final MapEntry(key: name, value: size) in windows.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name at ${scale}x text does not overflow', (tester) async {
        await pumpApp(tester, size: size, textScale: scale);
        for (final tab in tabs) {
          await openTab(tester, tab);
          expect(tester.takeException(), isNull, reason: tab);
        }
        await openTab(tester, 'Home');
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Settings');
      });
    }
  }

  for (final theme in ['Light', 'Dark']) {
    testWidgets('$theme theme meets accessibility guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(theme));
      await tester.pumpAndSettle();
      await _expectAccessible(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();
      for (final tab in tabs) {
        await openTab(tester, tab);
        await _expectAccessible(tester);
      }
      semantics.dispose();
    });
  }
}

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
