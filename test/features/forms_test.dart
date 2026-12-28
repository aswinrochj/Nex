import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/domain/local_date.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  // Date pickers open at the real current month when a field is empty.
  final thisMonth = LocalDate.of(DateTime.now());
  LocalDate inThisMonth(int day) =>
      LocalDate(thisMonth.year, thisMonth.month, day);

  group('opportunity', () {
    testWidgets('is added from the dashboard', (tester) async {
      final env = await pumpApp(tester);
      await tapText(tester, 'Add Internship');
      await enter(tester, 'Name', '  Summer internship ');
      await enter(tester, 'Organizer', 'Acme');
      await pickDay(tester, 'Registration deadline', 28);
      await tapText(tester, 'Save');

      final saved = (await env.db.select(env.db.opportunities).get()).single;
      expect(saved.name, 'Summer internship');
      expect(saved.organizer, 'Acme');
      expect(saved.category, OpportunityCategory.internship);
      final milestone = (await env.db.select(env.db.milestones).get()).single;
      expect(milestone.date, inThisMonth(28));

      await openTab(tester, 'Opportunities');
      expect(find.text('Summer internship'), findsOneWidget);
    });

    testWidgets('shows what is wrong and keeps the entries', (tester) async {
      final env = await pumpApp(tester);
      await tapText(tester, 'Add Hackathon');
      await enter(tester, 'Organizer', 'Acme');
      await enter(tester, 'Official website', 'javascript:alert(1)');
      await tapText(tester, 'Save');
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Check the highlighted fields.'), findsOneWidget);
      expect(find.text('Acme'), findsOneWidget);
      await enter(tester, 'Name', 'Hack');
      await tapText(tester, 'Save');
      expect(await env.db.select(env.db.opportunities).get(), isEmpty);
    });

    testWidgets('asks before unsaved changes are lost', (tester) async {
      await pumpApp(tester);
      await tapText(tester, 'Add Hackathon');
      await enter(tester, 'Name', 'Hack');
      await goBack(tester);
      expect(find.text('Discard changes?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(find.text('Hack'), findsOneWidget);
      await goBack(tester);
      await tapText(tester, 'Discard');
      expect(find.text('Good morning'), findsOneWidget);
    });

    testWidgets('gets a milestone, an edit and a deletion', (tester) async {
      final env = TestEnvironment();
      await env.opportunities.save(
        env.opportunity(),
        teamMembers: ['Asha'],
        registrationDeadline: null,
      );
      await pumpApp(tester, env: env);
      await openTab(tester, 'Opportunities');
      await tapText(tester, 'Smart India Hackathon');
      expect(find.textContaining('Asha'), findsOneWidget);

      await tapText(tester, 'Add milestone');
      await enter(tester, 'Title', 'Prototype demo');
      await pickDay(tester, 'Date', 15);
      await tapText(tester, 'Save');
      expect(find.text('Prototype demo'), findsOneWidget);

      await tapOn(tester, find.byTooltip('Edit'));
      await enter(tester, 'Name', 'SIH 2026');
      await tapText(tester, 'Save');
      expect(
        (await env.opportunities.find('o1'))!.opportunity.name,
        'SIH 2026',
      );
      expect(await env.db.select(env.db.milestones).get(), hasLength(1));

      await tapOn(tester, find.byTooltip('Show menu'));
      await tapText(tester, 'Delete');
      await tapText(tester, 'Cancel');
      expect(await env.opportunities.find('o1'), isNotNull);
      await tapOn(tester, find.byTooltip('Show menu'));
      await tapText(tester, 'Delete');
      await tapText(tester, 'Delete');
      expect(find.text('No opportunities yet'), findsOneWidget);
      expect(await env.db.select(env.db.milestones).get(), isEmpty);
    });
  });

  group('event', () {
    testWidgets('birthday quick action saves a yearly birthday', (
      tester,
    ) async {
      final env = await pumpApp(tester);
      await tapText(tester, 'Add Birthday');
      await tapText(tester, 'Save');
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Date is required'), findsOneWidget);
      await enter(tester, 'Name', "Asha's birthday");
      await pickDay(tester, 'Date', 15);
      await tapText(tester, 'Save');

      final event = (await env.db.select(env.db.events).get()).single;
      expect(event.category, EventCategory.birthday);
      expect(event.recurrence, Recurrence.yearly);
      expect(event.date, inThisMonth(15));
      expect(await env.db.select(env.db.reminders).get(), hasLength(2));
    });

    testWidgets('a repeating event can end and have an interval', (
      tester,
    ) async {
      final env = await pumpApp(tester);
      await tapText(tester, 'Add Event');
      await enter(tester, 'Name', 'Club meeting');
      await pickDay(tester, 'Date', 10);
      expect(find.text('Repeat every (weeks)'), findsNothing);
      await tapOn(tester, find.byType(DropdownButtonFormField<Recurrence>));
      await tester.tap(find.text(Recurrence.weekly.label).last);
      await tester.pumpAndSettle();
      await enter(tester, 'Repeat every (weeks)', '0');
      await tapText(tester, 'Save');
      expect(await env.db.select(env.db.events).get(), isEmpty);
      await enter(tester, 'Repeat every (weeks)', '2');
      await tapText(tester, 'Save');
      final event = (await env.db.select(env.db.events).get()).single;
      expect(event.recurrence, Recurrence.weekly);
      expect(event.recurrenceInterval, 2);
    });
  });

  group('interview', () {
    testWidgets('is added with a round', (tester) async {
      final env = await pumpApp(tester);
      await tapText(tester, 'Add Interview');
      await tapText(tester, 'Save');
      expect(find.text('Company is required'), findsOneWidget);
      expect(find.text('Job title is required'), findsOneWidget);
      await enter(tester, 'Company', 'Acme');
      await enter(tester, 'Job title', 'Engineer');
      await tapText(tester, 'Save');

      await tapText(tester, 'Interviews');
      await tapText(tester, 'Acme');
      await tapText(tester, 'Add round');
      await enter(tester, 'Round', 'Technical');
      await pickDay(tester, 'Date', 20);
      await enter(tester, 'Meeting link', 'https://meet.example.com/abc');
      await tapText(tester, 'Save');
      expect(find.text('Technical'), findsOneWidget);

      final round = (await env.db.select(env.db.interviewRounds).get()).single;
      expect(round.date, inThisMonth(20));
      expect(round.state, RoundState.scheduled);
    });
  });

  testWidgets('a default reminder can be removed from one deadline', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    await tapText(tester, 'Add Deadline');
    await enter(tester, 'Title', 'Essay');
    await pickDay(tester, 'Date', 25);
    await tapOn(tester, find.byTooltip('Remove reminder').first);
    await tapText(tester, 'Save');
    expect(await env.db.select(env.db.reminders).get(), hasLength(2));
  });
}
