import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:productivity_app/app/routes.dart';
import 'package:productivity_app/features/money/domain/money_category.dart';
import 'package:productivity_app/features/money/domain/money_settings.dart';
import 'package:productivity_app/features/money/ui/category_pie.dart';
import 'package:productivity_app/features/money/ui/money_card.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

const _question = 'How much is in your bank account?';

void main() {
  Future<void> open(WidgetTester tester, String route) async {
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push<void>(route),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String amount) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      amount,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('balance, spending and the low balance warning', (tester) async {
    final env = await pumpApp(tester);
    expect(find.text(_question), findsNothing);
    await tapText(tester, 'Track your balance and what you spend');
    await tapText(tester, 'Enter balance');
    await answer(tester, 'x');
    expect(find.text('Enter an amount, such as 2500'), findsOneWidget);
    await answer(tester, '500');
    expect(find.text('₹500'), findsWidgets);
    expect(find.textContaining('Low balance'), findsNothing);

    await tapText(tester, 'Add spending');
    await enter(tester, 'Amount', '400');
    expect(find.text('Leaves ₹100 in your account'), findsOneWidget);
    await enter(tester, 'Amount', '420.50');
    expect(
      find.text('Leaves ₹79.50 in your account, which is low'),
      findsOneWidget,
    );
    await enter(tester, 'What did you spend it on?', 'Train ticket');
    await tapText(tester, 'Food and drinks');
    await tester.tap(find.text('Travel').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');

    expect(find.text('₹79.50'), findsOneWidget);
    expect(find.text('Low balance: below ₹100'), findsOneWidget);
    await scrollTo(tester, find.text('Train ticket'));
    expect(find.text('-₹420.50'), findsOneWidget);
    final entry = (await env.db.select(env.db.moneyEntries).get()).single;
    expect(entry.amount, 42050);
    expect(entry.category, MoneyCategory.travel);

    await goBack(tester);
    await scrollTo(tester, find.text('Low balance: ₹79.50'));
    final card = tester.widget<Card>(
      find.descendant(of: find.byType(MoneyCard), matching: find.byType(Card)),
    );
    final scheme = Theme.of(tester.element(find.byType(MoneyCard))).colorScheme;
    expect(card.color, scheme.errorContainer);
  });

  testWidgets('money received raises the balance', (tester) async {
    final env = TestEnvironment();
    await env.money.setOpening(d('2026-03-01'), 5000);
    await pumpApp(tester, env: env);
    await open(tester, Routes.money);
    expect(find.text('Low balance: below ₹100'), findsOneWidget);
    await tapText(tester, 'Add money received');
    await enter(tester, 'Amount', '1000');
    await tapText(tester, 'Save');
    expect(find.text('₹1,050'), findsOneWidget);
    expect(find.text('Low balance: below ₹100'), findsNothing);
  });

  testWidgets('an entry can be edited and deleted', (tester) async {
    final env = TestEnvironment();
    await env.money.setOpening(d('2026-03-01'), 100000);
    await env.money.save(env.moneyEntry(note: 'Lunch'));
    await pumpApp(tester, env: env);
    await open(tester, Routes.money);
    await tapText(tester, 'Lunch');
    await enter(tester, 'Amount', '300');
    expect(find.text('Leaves ₹700 in your account'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(find.text('₹700'), findsOneWidget);
    await tapText(tester, 'Lunch');
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('₹1,000'), findsWidgets);
    expect(await env.db.select(env.db.moneyEntries).get(), isEmpty);
  });

  testWidgets('the app asks once when a new month starts', (tester) async {
    final env = TestEnvironment(now: DateTime(2026, 4, 1, 8));
    await env.money.setOpening(d('2026-03-01'), 100000);
    await env.money.save(env.moneyEntry());
    await pumpApp(tester, env: env);
    expect(find.text(_question), findsOneWidget);
    expect(find.text('By your entries: ₹750'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    // Reopening the app does not ask again, but the card still does.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_question), findsNothing);
    await tapText(tester, 'Enter your bank balance for this month');
    await tapText(tester, 'Enter balance');
    await tester.tap(find.text('By your entries: ₹750'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₹750'), findsWidgets);
  });

  testWidgets('the app asks when it stays open into a new month', (
    tester,
  ) async {
    final env = TestEnvironment();
    await env.money.setOpening(d('2026-03-01'), 100000);
    await pumpApp(tester, env: env);
    expect(find.text(_question), findsNothing);
    env.now = DateTime(2026, 4, 1, 8);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text(_question), findsOneWidget);
    await answer(tester, '640');
    final balances = await env.db.select(env.db.monthlyBalances).get();
    expect(balances.last.amount, 64000);
  });

  testWidgets('open pages move on when a new month starts', (tester) async {
    final env = TestEnvironment();
    await env.money.setOpening(d('2026-03-01'), 100000);
    await env.money.save(env.moneyEntry());
    await pumpApp(tester, env: env);
    Future<void> reopenOn(DateTime now) async {
      env.now = now;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    }

    await open(tester, Routes.money);
    await reopenOn(DateTime(2026, 4, 1, 9));
    expect(find.text('April 2026'), findsOneWidget);
    expect(find.text('Enter balance'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('₹750'), findsOneWidget);
    // A month that the user chose stays.
    await reopenOn(DateTime(2026, 4, 2, 9));
    expect(find.text('March 2026'), findsOneWidget);

    await open(tester, Routes.moneyReport);
    await reopenOn(DateTime(2026, 5, 1, 9));
    expect(find.text('May 2026'), findsOneWidget);
  });

  testWidgets('the question can be turned off', (tester) async {
    final env = TestEnvironment(now: DateTime(2026, 4, 1, 8));
    await env.money.setOpening(d('2026-03-01'), 100000);
    await env.settings.setMoney(const MoneySettings(asksMonthly: false));
    await pumpApp(tester, env: env);
    expect(find.text(_question), findsNothing);
  });

  testWidgets('limits show what is left', (tester) async {
    final env = TestEnvironment();
    await env.money.setOpening(d('2026-03-01'), 1000000);
    await env.money.save(env.moneyEntry(amount: 60000));
    await pumpApp(tester, env: env);
    await open(tester, Routes.moneySettings);
    await tapText(tester, 'All spending');
    await answer(tester, '3300');
    await tapText(tester, 'Food and drinks');
    await answer(tester, '500');
    await goBack(tester);
    await open(tester, Routes.money);
    await scrollTo(tester, find.text('₹600 of ₹3,300 spent, ₹2,700 left'));
    expect(
      find.text('You can spend ₹100 a day until the end of the month.'),
      findsOneWidget,
    );
    expect(find.text('₹600 of ₹500 spent, ₹100 over'), findsOneWidget);
  });

  group('the report', () {
    late TestEnvironment env;
    late List<(String, String, List<int>)> shared;

    Future<void> start(WidgetTester tester) async {
      env = TestEnvironment();
      shared = [];
      await env.money.setOpening(d('2026-03-01'), 100000);
      await env.money.save(env.moneyEntry(amount: 30000, note: 'Groceries'));
      await env.money.save(
        env.moneyEntry(id: 'x2', amount: 10000, category: MoneyCategory.travel),
      );
      await env.money.save(
        env.moneyEntry(
          id: 'x3',
          amount: 50000,
          category: MoneyCategory.health,
          date: '2026-02-10',
        ),
      );
      await pumpApp(
        tester,
        env: env,
        shareReport: (name, type, bytes) async =>
            shared.add((name, type, bytes)),
      );
      await open(tester, Routes.moneyReport);
    }

    List<MoneyCategory> slices(WidgetTester tester) => [
      for (final part
          in tester.widget<CategoryPie>(find.byType(CategoryPie)).parts)
        part.category,
    ];

    testWidgets('follows the filter', (tester) async {
      await start(tester);
      await scrollTo(tester, find.byType(CategoryPie));
      expect(slices(tester), [MoneyCategory.food, MoneyCategory.travel]);
      await scrollTo(tester, find.text('75%').last);
      await scrollTo(tester, find.text('₹100 less than in February.'));

      await scrollTo(tester, find.byTooltip('Previous month'));
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('February 2026'), findsOneWidget);
      await scrollTo(tester, find.byType(CategoryPie));
      expect(slices(tester), [MoneyCategory.health]);

      await scrollTo(tester, find.text('All time'));
      await tester.tap(find.text('All time'));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byType(CategoryPie));
      expect(slices(tester), hasLength(3));
      await scrollTo(tester, find.text('Spent by month'));

      await scrollTo(tester, find.widgetWithText(ChoiceChip, 'Received'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Received'));
      await tester.pumpAndSettle();
      expect(find.byType(CategoryPie), findsNothing);
      await scrollTo(tester, find.text('Nothing received'));
    });

    Future<void> share(WidgetTester tester, String how) async {
      await tester.tap(find.byTooltip('Share report'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(how));
        await tester.pumpAndSettle();
        // Drawing the picture takes real time.
        for (var i = 0; i < 100 && shared.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();
    }

    testWidgets('is shared as a spreadsheet', (tester) async {
      await start(tester);
      await share(tester, 'Share as spreadsheet (CSV)');
      final (name, type, bytes) = shared.single;
      expect(name, 'money-march-2026.csv');
      expect(type, 'text/csv');
      final text = utf8.decode(bytes);
      expect(text, contains('2026-03-04,Spent,Food and drinks,Groceries,300'));
      expect(text, isNot(contains('Health')));
    });

    testWidgets('is shared as a picture', (tester) async {
      await start(tester);
      await share(tester, 'Share as picture');
      final (name, type, bytes) = shared.single;
      expect(name, 'money-march-2026.png');
      expect(type, 'image/png');
      expect(bytes.take(4), [0x89, 0x50, 0x4E, 0x47]);
    });
  });
}
