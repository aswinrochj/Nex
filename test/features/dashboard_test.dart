import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/dashboard/domain/greeting.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  test('greeting changes at its boundaries', () {
    String at(int hour, [int minute = 0]) =>
        greetingFor(DateTime(2026, 1, 1, hour, minute));
    expect(at(0), 'Good night');
    expect(at(4, 59), 'Good night');
    expect(at(5), 'Good morning');
    expect(at(11, 59), 'Good morning');
    expect(at(12), 'Good afternoon');
    expect(at(16, 59), 'Good afternoon');
    expect(at(17), 'Good evening');
    expect(at(23, 59), 'Good evening');
  });

  testWidgets('shows greeting, date and all quick actions', (tester) async {
    await pumpApp(tester);
    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Thursday, 5 March 2026'), findsOneWidget);
    for (final noun in [
      'Hackathon',
      'Internship',
      'Interview',
      'Birthday',
      'Event',
      'Deadline',
    ]) {
      expect(find.text('Add $noun'), findsOneWidget);
    }
  });

  testWidgets('date refreshes when the app resumes on another day', (
    tester,
  ) async {
    final env = TestEnvironment(now: DateTime(2026, 3, 5, 22));
    await pumpApp(tester, env: env);
    expect(find.text('Good evening'), findsOneWidget);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    env.now = DateTime(2026, 3, 6, 7);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Good morning'), findsOneWidget);
    expect(find.text('Friday, 6 March 2026'), findsOneWidget);
  });

  testWidgets('tracker shortcuts open interviews and deadlines', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final (label, content) in [
      ('Interviews', 'No interviews yet'),
      ('Deadlines', 'No deadlines yet'),
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text(content), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
