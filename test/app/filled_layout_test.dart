import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:productivity_app/app/routes.dart';
import 'package:productivity_app/core/domain/record_ref.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';
import '../support/sample_data.dart';

/// Every full-screen route, with long content in it.
const _round = RecordRef(RecordType.round, 'r1');
const _milestone = RecordRef(RecordType.milestone, 'm1');
const _records = [
  RecordRef(RecordType.opportunity, 'o1'),
  RecordRef(RecordType.interview, 'i1'),
  RecordRef(RecordType.event, 'e1'),
  RecordRef(RecordType.deadline, 'd1'),
];
final _routes = [
  for (final record in _records) ...[
    Routes.record(record),
    Routes.edit(record),
    Routes.card(record),
  ],
  Routes.edit(_round),
  Routes.edit(_milestone),
  Routes.newMilestone('o1'),
  Routes.newRound('i1'),
  Routes.interviews,
  Routes.deadlines,
  Routes.search,
  Routes.alerts,
  Routes.newAlert,
  Routes.money,
  Routes.moneyReport,
  Routes.moneySettings,
  Routes.newMoneyEntry(income: true),
  Routes.moneyEntry('x1'),
  Routes.upcomingReminders,
  Routes.settings,
  Routes.reminderSettings,
  Routes.backup,
  Routes.privacy,
];
const _tabs = [
  Routes.home,
  Routes.opportunities,
  Routes.calendar,
  Routes.events,
  Routes.analytics,
];

const _long =
    'International Collegiate Programming and Innovation Championship 2026';

void main() {
  Future<TestEnvironment> environment(WidgetTester tester) async {
    final env = TestEnvironment();
    await tester.runAsync(() async {
      await fill(env);
      for (final id in ['o1', 'o2']) {
        await env.opportunities.save(
          env.opportunity(id: id, name: _long),
          teamMembers: ['Asha', 'Ravi'],
          registrationDeadline: d('2026-03-05'),
        );
      }
    });
    return env;
  }

  /// Opens every screen, calls [check] at the top, and scrolls to its end.
  Future<void> visitAll(
    WidgetTester tester,
    Future<void> Function(String route) check,
  ) async {
    Future<void> look(String route) async {
      try {
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 10),
        );
      } on FlutterError {
        fail('$route keeps loading or animating');
      }
      await check(route);
      final lists = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .hitTestable();
      if (lists.evaluate().isEmpty) return;
      final position = tester.state<ScrollableState>(lists.first).position;
      while (position.pixels < position.maxScrollExtent) {
        position.jumpTo(
          (position.pixels + position.viewportDimension / 2).clamp(
            0,
            position.maxScrollExtent,
          ),
        );
        await tester.pumpAndSettle();
        await check(route);
      }
    }

    GoRouter router() =>
        GoRouter.of(tester.element(find.byType(Scaffold).hitTestable().last));

    for (final tab in _tabs) {
      router().go(tab);
      await look(tab);
    }
    for (final route in _routes) {
      final current = router();
      current.push<void>(route).ignore();
      await look(route);
      expect(find.text('Not found'), findsNothing, reason: route);
      current.pop();
      await tester.pumpAndSettle();
    }
  }

  for (final (size, scale) in const [
    (Size(320, 568), 2.0),
    (Size(320, 568), 1.0),
    (Size(360, 740), 1.3),
    (Size(740, 360), 1.0),
    (Size(1280, 800), 1.0),
  ]) {
    testWidgets('nothing overflows at $size, ${scale}x text', (tester) async {
      await pumpApp(
        tester,
        env: await environment(tester),
        size: size,
        textScale: scale,
      );
      await visitAll(tester, (route) async {
        expect(tester.takeException(), isNull, reason: route);
      });
    });
  }

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('screens are accessible in the ${theme.name} theme', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final env = await environment(tester);
      await env.settings.setThemeMode(theme);
      await pumpApp(tester, env: env);
      final problems = <String>{};
      await visitAll(tester, (route) async {
        for (final guideline in [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
          textContrastGuideline,
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$route: ${result.reason}');
        }
      });
      expect(problems.join('\n'), isEmpty);
      semantics.dispose();
    });
  }
}
