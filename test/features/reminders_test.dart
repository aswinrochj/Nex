import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/reminders/domain/reminder_defaults.dart';
import 'package:productivity_app/features/reminders/domain/reminder_spec.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';
import '../support/sample_data.dart';

const _interview = RecordRef(RecordType.interview, 'i1');
const _event = RecordRef(RecordType.event, 'e1');
const _deadline = RecordRef(RecordType.deadline, 'd1');

void main() {
  final custom = ReminderSpec.absolute(
    d('2026-03-08'),
    t('18:30'),
    message: 'Pay the fee',
  );

  Future<List<ReminderSpec>> customOf(TestEnvironment env, RecordRef owner) =>
      env.reminders
          .read(owner)
          .then((specs) => specs.where((s) => s.isCustom).toList());

  group('custom reminders', () {
    late TestEnvironment env;
    setUp(() => env = TestEnvironment()); // 5 March 2026, 08:00

    Future<List<String>> alerts() async {
      await env.scheduler.sync();
      return [
        for (final r in env.gateway.scheduled.values)
          '${r.fireAt.toIso8601String().substring(0, 16)} ${r.title}: '
                  '${r.body}'
              // DateFormat separates AM and PM with a narrow space.
              .replaceAll('\u202f', ' '),
      ];
    }

    Future<void> saveOpportunity([
      OpportunityStatus status = OpportunityStatus.interested,
    ]) => env.opportunities.save(
      env.opportunity(status: status),
      teamMembers: [],
      registrationDeadline: null,
    );

    test('work on every type of record, even without a date', () async {
      await saveOpportunity();
      await env.milestones.save(env.milestone(), reminders: [], notes: '');
      await env.interviews.save(env.interview());
      await env.interviews.saveRound(env.round(), reminders: [], notes: '');
      await env.events.save(env.event(), reminders: [], notes: '');
      await env.deadlines.save(env.deadline(), reminders: [], notes: '');
      for (final (type, id) in [
        (RecordType.opportunity, 'o1'),
        (RecordType.milestone, 'm1'),
        (RecordType.interview, 'i1'),
        (RecordType.round, 'r1'),
        (RecordType.event, 'e1'),
        (RecordType.deadline, 'd1'),
      ]) {
        await env.reminders.add(RecordRef(type, id), custom);
      }
      expect(await alerts(), [
        for (final about in [
          'Smart India Hackathon · Hackathon',
          'Round 1 · Smart India Hackathon · In 24 days, 1 Apr 2026',
          'Acme · Engineer',
          'Technical · Acme · Engineer · In 2 days, 10 Mar 2026 · 3:00 PM',
          "Asha's birthday · Birthday",
          'Lab report · Assignment · In 7 days, 15 Mar 2026',
        ])
          '2026-03-08T18:30 Pay the fee: $about',
      ]);
      expect(
        env.gateway.scheduled.values.every((r) => r.exact),
        isTrue,
        reason: 'the user asked for a precise time',
      );
    });

    test('without a message are named after the record', () async {
      await saveOpportunity();
      await env.reminders.add(
        o1Ref,
        ReminderSpec.absolute(d('2026-03-08'), t('18:30')),
      );
      expect(await alerts(), [
        '2026-03-08T18:30 Smart India Hackathon: Hackathon',
      ]);
    });

    test('are silent once the record is abandoned or done', () async {
      await saveOpportunity();
      await env.interviews.save(env.interview());
      await env.deadlines.save(env.deadline(), reminders: [], notes: '');
      for (final owner in [o1Ref, _interview, _deadline]) {
        await env.reminders.add(owner, custom);
      }
      expect(await alerts(), hasLength(3));
      await env.opportunities.setStatus('o1', OpportunityStatus.withdrawn);
      await env.interviews.setStatus('i1', InterviewStatus.rejected);
      await env.deadlines.setStatus('d1', DeadlineStatus.completed);
      expect(await alerts(), isEmpty);
      await env.opportunities.setStatus('o1', OpportunityStatus.registered);
      expect(await alerts(), hasLength(1));
    });

    test('hide their message with the other details', () async {
      await saveOpportunity();
      await env.reminders.add(o1Ref, custom);
      await env.settings.setHideNotificationDetails(hide: true);
      expect((await alerts()).single, isNot(contains('Pay')));
    });

    test('fire more than a year ahead', () async {
      await saveOpportunity();
      await env.reminders.add(
        o1Ref,
        ReminderSpec.absolute(d('2028-01-01'), t('09:00')),
      );
      expect(await alerts(), hasLength(1));
    });

    test('are added once, and go when deleted with the record', () async {
      await saveOpportunity();
      await env.reminders.add(o1Ref, custom);
      await env.reminders.add(o1Ref, custom);
      expect(await customOf(env, o1Ref), [custom]);
      await env.opportunities.delete('o1');
      expect(await env.db.select(env.db.reminders).get(), isEmpty);
      expect(await alerts(), isEmpty);
    });

    test('survive an edit of the application and its follow-up', () async {
      await env.interviews.save(env.interview(followUpOn: '2026-03-30'));
      await env.reminders.add(_interview, custom);
      await env.interviews.save(env.interview());
      expect(await env.reminders.read(_interview), [custom]);
      await env.interviews.save(env.interview(), customReminders: []);
      expect(await env.reminders.read(_interview), isEmpty);
    });

    test('of a deadline survive an edit of its opportunity', () async {
      Future<void> save(List<ReminderSpec> reminders) => env.opportunities.save(
        env.opportunity(),
        teamMembers: [],
        registrationDeadline: d('2026-03-20'),
        reminders: reminders,
      );
      final before = ReminderSpec.daysBefore(2, t('10:00'));
      await save([before, custom]);
      final id = (await env.opportunities.find('o1'))!.registrationDeadline!.id;
      final milestone = RecordRef(RecordType.milestone, id);
      expect(await env.reminders.read(o1Ref), [custom]);
      expect(await env.reminders.read(milestone), [before]);

      await env.reminders.add(milestone, custom);
      await save([]);
      expect(await env.reminders.read(o1Ref), isEmpty);
      expect(await env.reminders.read(milestone), [custom]);
    });

    test('are copied with their opportunity', () async {
      await saveOpportunity();
      await env.reminders.add(o1Ref, custom);
      final copy = await env.opportunities.duplicate('o1');
      expect(
        await env.reminders.read(RecordRef(RecordType.opportunity, copy)),
        [custom],
      );
    });
  });

  test('upcoming lists the next alert of each reminder, in order', () async {
    final env = TestEnvironment();
    await env.events.save(
      env.event(),
      reminders: ReminderGroup.birthday.initial,
      notes: '',
    );
    await env.reminders.add(_event, custom);
    await env.reminders.add(
      _event,
      ReminderSpec.absolute(d('2026-03-01'), t('09:00')),
    );
    await env.settings.setHideNotificationDetails(hide: true);
    final upcoming = await env.scheduler.upcoming();
    expect(
      [for (final item in upcoming) (item.fireAt, item.title)],
      [
        (DateTime(2026, 3, 8, 18, 30), 'Pay the fee'),
        (DateTime(2026, 3, 19, 9), "Asha's birthday"),
        (DateTime(2026, 3, 20, 9), "Asha's birthday"),
      ],
      reason: 'the app itself never hides details',
    );
  });

  /// Fills the open dialog. Its date picker opens at the real current month.
  Future<void> fillDialog(WidgetTester tester, String message) async {
    await enter(tester, 'Message (optional)', message);
    Finder inDialog(String label) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(label),
    );
    await tester.tap(inDialog('Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('28').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Add');
  }

  Future<TestEnvironment> openRecord(
    WidgetTester tester,
    String title, {
    DateTime? now,
  }) async {
    final env = TestEnvironment(now: now);
    await tester.runAsync(() async {
      await env.opportunities.save(
        env.opportunity(name: 'HackX'),
        teamMembers: [],
        registrationDeadline: d('2026-03-20'),
      );
      await env.interviews.save(env.interview());
      await env.events.save(env.event(), reminders: [], notes: '');
      await env.deadlines.save(env.deadline(), reminders: [], notes: '');
    });
    await pumpApp(tester, env: env);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), title);
    await tester.pumpAndSettle();
    await tapOn(tester, find.widgetWithText(ListTile, title).last);
    return env;
  }

  for (final (title, owner) in [
    ('HackX', o1Ref),
    ('Acme', _interview),
    ("Asha's birthday", _event),
    ('Lab report', _deadline),
  ]) {
    testWidgets('$title gets a custom reminder from its page', (tester) async {
      final env = await openRecord(tester, title);
      await tapText(tester, 'Add custom reminder');
      await fillDialog(tester, 'Pay the fee');
      await scrollTo(tester, find.text('Pay the fee'));
      expect((await customOf(env, owner)).single.message, 'Pay the fee');
      expect(
        env.gateway.scheduled.values.map((r) => r.title),
        contains('Pay the fee'),
      );

      final tile = find.widgetWithText(ListTile, 'Pay the fee');
      await tapOn(
        tester,
        find.descendant(of: tile, matching: find.byTooltip('Delete reminder')),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(await customOf(env, owner), isEmpty);
    });
  }

  testWidgets('an opportunity shows when it will alert', (tester) async {
    await openRecord(tester, 'HackX');
    await scrollTo(tester, find.textContaining('16 Mar 2026, 9:00'));
    expect(find.textContaining('4 days before at 9:00'), findsOneWidget);
    await scrollTo(tester, find.textContaining('20 Mar 2026, 9:00'));
  });

  testWidgets('a rejected opportunity says why it is silent', (tester) async {
    final env = await openRecord(tester, 'HackX');
    await env.opportunities.setStatus('o1', OpportunityStatus.rejected);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.textContaining('Reminders are off because'));
    expect(find.text('Add custom reminder'), findsNothing);
  });

  testWidgets('a moment in the past is refused', (tester) async {
    final env = await openRecord(tester, 'HackX', now: DateTime(2099));
    await tapText(tester, 'Add custom reminder');
    await fillDialog(tester, 'Too late');
    expect(find.text('This time has already passed'), findsOneWidget);
    expect(await customOf(env, o1Ref), isEmpty);
  });

  testWidgets('a new hackathon gets a custom reminder in its form', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    await tapText(tester, 'Add Hackathon');
    await enter(tester, 'Name', 'HackX');
    expect(find.textContaining('need a deadline date'), findsOneWidget);
    await tapText(tester, 'Add reminder');
    expect(find.text('1 hour before'), findsNothing);
    await tapText(tester, 'Custom message, date and time');
    await fillDialog(tester, 'Form the team');
    await tapText(tester, 'Save');
    final saved = (await env.db.select(env.db.reminders).get()).single;
    expect(saved.message, 'Form the team');
    expect(saved.opportunityId, isNotNull);
  });

  testWidgets('any number of weeks or hours before can be chosen', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    await tapText(tester, 'Add Deadline');
    await enter(tester, 'Title', 'Essay');
    await pickDay(tester, 'Date', 25);

    Future<void> add(String unit, String amount) async {
      await tapText(tester, 'Add reminder');
      await tapText(tester, 'Another time before');
      await tapText(tester, 'Days');
      await tester.tap(find.text(unit).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Number'), amount);
      await tapText(tester, 'Next');
    }

    await add('Hours', '0');
    expect(find.text('Enter a number from 1 to 720'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Number'), '5');
    await tapText(tester, 'Next');
    expect(find.text('5 hours before'), findsOneWidget);
    expect(find.textContaining('need a time'), findsOneWidget);

    await add('Weeks', '2');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('14 days before at 9:00'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(await env.db.select(env.db.reminders).get(), hasLength(5));
  });

  testWidgets('says when precise reminders may be late, and fixes it', (
    tester,
  ) async {
    final env = await openRecord(tester, 'HackX');
    env.gateway.allowed = (notifications: true, exactAlarms: false);
    await env.reminders.add(o1Ref, custom);
    await tester.pumpAndSettle();
    await tapText(tester, 'Precise timing is off');
    expect(env.gateway.allowed.exactAlarms, isTrue);
    expect(find.text('Precise timing is off'), findsNothing);
  });

  testWidgets('every alert is listed, and a test can be sent', (tester) async {
    final env = TestEnvironment();
    await tester.runAsync(() => fill(env));
    await pumpApp(tester, env: env);
    await tapText(tester, 'Reminders');
    expect(find.text('Upcoming reminders'), findsOneWidget);
    await tapText(tester, 'Test a reminder in 1 minute');
    expect(env.gateway.tests, 1);
    expect(find.textContaining('Close the app now'), findsOneWidget);
    await scrollTo(tester, find.text('Pay the fee'));
    await tapText(tester, 'Pay the fee');
    expect(find.text('Timeline'), findsOneWidget, reason: 'opens the record');
  });
}
