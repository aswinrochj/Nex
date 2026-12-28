import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';
import '../support/sample_data.dart';

void main() {
  /// The app with a record of every kind, on 5 March 2026.
  Future<TestEnvironment> pumpFilled(WidgetTester tester) async {
    final env = TestEnvironment();
    await tester.runAsync(() => fill(env));
    return pumpApp(tester, env: env);
  }

  testWidgets('dashboard shows what is next', (tester) async {
    await pumpFilled(tester);
    expect(find.text('Technical'), findsWidgets);
    await scrollTo(tester, find.text('Registration deadline'));
  });

  testWidgets('calendar opens a day and its records', (tester) async {
    await pumpFilled(tester);
    await openTab(tester, 'Calendar');
    expect(find.text('March 2026'), findsOneWidget);
    await tester.tap(find.text('10').hitTestable().first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Technical');
    expect(find.text('Rounds'), findsOneWidget);
    await goBack(tester);

    await tapOn(tester, find.byTooltip('Next month'));
    expect(find.text('April 2026'), findsOneWidget);
    await tapText(tester, 'Today');
    expect(find.text('March 2026'), findsOneWidget);
  });

  testWidgets('calendar switches between month, week and day', (tester) async {
    await pumpFilled(tester);
    await openTab(tester, 'Calendar');
    await tapText(tester, 'Week');
    await tapOn(tester, find.byTooltip('Next week'));
    expect(find.text('Technical'), findsOneWidget);
    await tapText(tester, 'Day');
    await tapOn(tester, find.byTooltip('Previous day'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('analytics state what each rate is out of', (tester) async {
    final env = TestEnvironment();
    for (final (id, status) in [
      ('waiting', OpportunityStatus.submitted),
      ('in', OpportunityStatus.shortlisted),
      ('out', OpportunityStatus.rejected),
    ]) {
      await env.opportunities.save(
        env.opportunity(id: id, status: status),
        teamMembers: [],
        registrationDeadline: null,
      );
    }
    await pumpApp(tester, env: env);
    await openTab(tester, 'Analytics');
    await scrollTo(tester, find.text('1 of 2 shortlisted or rejected'));
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('search finds records and opens them', (tester) async {
    await pumpFilled(tester);
    await tapOn(tester, find.byTooltip('Search'));
    await tester.enterText(find.byType(TextField), 'asha');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tapText(tester, "Asha's birthday");
    expect(find.byTooltip('Edit'), findsOneWidget);
  });

  testWidgets('opportunities can be filtered', (tester) async {
    final env = TestEnvironment();
    for (final (id, name, status) in [
      ('a', 'First hack', OpportunityStatus.interested),
      ('b', 'Second hack', OpportunityStatus.winner),
    ]) {
      await env.opportunities.save(
        env.opportunity(id: id, name: name, status: status),
        teamMembers: [],
        registrationDeadline: null,
      );
    }
    await pumpApp(tester, env: env);
    await openTab(tester, 'Opportunities');
    await tapText(tester, 'Status');
    await tester.tap(find.text('Winner').last);
    await tester.pumpAndSettle();
    expect(find.text('First hack'), findsNothing);
    expect(find.text('Second hack'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
  });

  group('backup screen', () {
    /// Lets real file access finish, which fake time never does.
    Future<void> settleFiles(WidgetTester tester, Finder until) async {
      for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Not pumpAndSettle: the progress bar moves behind the dialogs.
      await tester.pump(const Duration(seconds: 1));
      expect(until, findsOneWidget);
    }

    testWidgets('previews and restores an automatic copy', (tester) async {
      final env = TestEnvironment();
      await tester.runAsync(() async {
        await fill(env);
        await env.backup.writeAutomaticCopy();
        await env.deadlines.delete('d1');
      });
      await pumpApp(tester, env: env);
      await tapOn(tester, find.byTooltip('Settings'));
      await tapText(tester, 'Backup and restore');

      final options = find.text('Restore an automatic backup');
      await scrollTo(tester, options);
      await tester.tap(options);
      await settleFiles(tester, find.text('Restore from'));
      await tester.tap(find.textContaining(':').last);
      await settleFiles(tester, find.text('Restore this backup?'));
      expect(find.text('Deadlines: 1'), findsOneWidget);
      expect(await env.db.select(env.db.deadlines).get(), isEmpty);

      await tester.tap(find.text('Replace and restore'));
      await settleFiles(tester, find.textContaining('Restored 4 records'));
      expect(await env.db.select(env.db.deadlines).get(), hasLength(1));
    });
  });

  testWidgets('erasing everything needs two confirmations', (tester) async {
    final env = await pumpFilled(tester);
    await tapOn(tester, find.byTooltip('Settings'));
    await tapText(tester, 'Delete all data');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Cancel');
    expect(await env.opportunities.find('o1'), isNotNull);
  });
}
