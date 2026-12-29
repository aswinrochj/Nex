import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/milestones/domain/milestone_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_views.dart';
import 'package:productivity_app/features/smart_import/domain/extracted_details.dart';
import 'package:productivity_app/features/smart_import/domain/import_draft.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

ImportDraft draft({
  RecordType type = RecordType.opportunity,
  String name = 'VLSI Design Conference 2026',
  String? organizer = 'IEEE',
  String? registrationUrl = 'https://example.com/apply',
  List<DraftDate>? dates,
  EventCategory eventCategory = EventCategory.meeting,
}) => ImportDraft(
  type: type,
  name: name,
  organizer: organizer,
  category: OpportunityCategory.conference,
  eventCategory: eventCategory,
  location: 'Bengaluru',
  registrationUrl: registrationUrl,
  details: 'Travel: mentioned',
  originalText: 'The pasted text',
  dates:
      dates ??
      [
        DraftDate(
          kind: DateKind.event,
          title: 'Event',
          date: d('2026-05-02'),
          endDate: d('2026-05-06'),
          time: t('09:30'),
        ),
        DraftDate(
          kind: DateKind.registration,
          title: 'Registration deadline',
          date: d('2026-04-10'),
          time: t('17:00'),
        ),
        DraftDate(
          kind: DateKind.fellowship,
          title: 'Fellowship application deadline',
          date: d('2026-04-01'),
        ),
      ],
);

const pasted =
    'VLSI Design Workshop by IEEE will be held on 10 April 2026 at 10 am in '
    'Chennai. Register before 1 April 2026 at https://example.com/apply. '
    'Free registration.';

void main() {
  group('saving', () {
    late TestEnvironment env;
    setUp(() => env = TestEnvironment());

    test('an opportunity keeps every detail', () async {
      final ref = await env.imports.saveNew(draft());
      final saved = (await env.opportunities.find(ref.id))!;
      final o = saved.opportunity;
      expect(o.name, 'VLSI Design Conference 2026');
      expect(o.organizer, 'IEEE');
      expect(o.category, OpportunityCategory.conference);
      expect(o.status, OpportunityStatus.interested);
      expect(o.description, 'Travel: mentioned\nLocation: Bengaluru');
      expect(o.registrationUrl, 'https://example.com/apply');
      expect(
        [for (final m in saved.milestones) (m.title, m.category, '${m.date}')],
        [
          (
            'Fellowship application deadline',
            MilestoneCategory.submissionDeadline,
            '2026-04-01',
          ),
          (
            'Registration deadline',
            MilestoneCategory.registrationDeadline,
            '2026-04-10',
          ),
          ('Event', MilestoneCategory.finalEvent, '2026-05-02'),
        ],
      );
      expect(saved.milestones[1].time, t('17:00'));
      expect(saved.milestones[2].description, 'Until 6 May 2026\nBengaluru');
      expect((await env.notes.watch(ref).first).single.body, 'The pasted text');
    });

    test('its dates get the usual reminders and calendar entries', () async {
      await env.imports.saveNew(draft());
      await env.scheduler.sync();
      final fireAt = [
        for (final r in env.gateway.scheduled.values) '${r.fireAt}',
      ]..sort();
      expect(fireAt, [
        // Four days before each deadline and on the day, and before the event.
        '2026-03-28 09:00:00.000',
        '2026-04-01 09:00:00.000',
        '2026-04-06 09:00:00.000',
        '2026-04-10 09:00:00.000',
        '2026-05-01 09:00:00.000',
      ]);
    });

    test('a second registration date does not break the first', () async {
      DraftDate registration(String date) => DraftDate(
        kind: DateKind.registration,
        title: 'Registration deadline',
        date: d(date),
      );
      final ref = await env.imports.saveNew(
        draft(dates: [registration('2026-04-10'), registration('2026-04-20')]),
      );
      final saved = (await env.opportunities.find(ref.id))!;
      expect(saved.registrationDeadline!.date, d('2026-04-10'));
      expect(saved.milestones, hasLength(2));
    });

    test('an event keeps the other dates in its description', () async {
      final ref = await env.imports.saveNew(draft(type: RecordType.event));
      final e = (await env.events.find(ref.id))!;
      expect(e.date, d('2026-05-02'));
      expect(e.startTime, t('09:30'));
      expect(e.location, 'Bengaluru');
      expect(e.link, 'https://example.com/apply');
      expect(e.recurrence, Recurrence.none);
      expect(e.description, contains('Until 6 May 2026'));
      expect(e.description, contains('Registration deadline: 10 Apr 2026'));
      expect(await env.notes.readSingle(ref), 'The pasted text');
    });

    test('a birthday repeats every year', () async {
      final ref = await env.imports.saveNew(
        draft(type: RecordType.event, eventCategory: EventCategory.birthday),
      );
      expect((await env.events.find(ref.id))!.recurrence, Recurrence.yearly);
    });

    test('survives a backup and restore', () async {
      final ref = await env.imports.saveNew(draft());
      final file = await env.backup.exportArchive(password: testPassword);
      final other = TestEnvironment();
      await other.backup.restore(
        await other.backup.inspect(file.file.path, password: testPassword),
      );
      final restored = (await other.opportunities.find(ref.id))!;
      expect(restored.opportunity.category, OpportunityCategory.conference);
      expect(restored.milestones, hasLength(3));
      expect(
        (await other.notes.watch(ref).first).single.body,
        'The pasted text',
      );
      await env.scheduler.sync();
      await other.scheduler.sync();
      await other.scheduler.sync();
      expect(
        other.gateway.scheduled.length,
        env.gateway.scheduled.length,
        reason: 'no alarm is lost or doubled',
      );
    });
  });

  group('duplicates', () {
    late TestEnvironment env;
    setUp(() async {
      env = TestEnvironment();
      await env.imports.saveNew(draft());
    });

    Future<List<String>> reasons(ImportDraft draft) async =>
        (await env.imports.findDuplicates(draft)).firstOrNull?.reasons ?? [];

    test('the same announcement is found', () async {
      expect(await reasons(draft()), [
        'Same name',
        'Same link',
        'Same date',
        'Same organizer',
      ]);
    });

    test('so is another wording', () async {
      expect(
        await reasons(
          draft(name: 'Conference on VLSI Design', registrationUrl: null),
        ),
        ['Similar name', 'Same date', 'Same organizer'],
      );
    });

    test('the same link is enough', () async {
      expect(
        await reasons(
          draft(
            name: 'Something else',
            organizer: null,
            registrationUrl: 'http://www.example.com/apply/',
            dates: [],
          ),
        ),
        ['Same link'],
      );
    });

    test('other events are not', () async {
      expect(
        await reasons(
          draft(
            name: 'Robotics Workshop',
            registrationUrl: 'https://example.com/robotics',
          ),
        ),
        isEmpty,
      );
    });

    test('adding to a record changes nothing that is there', () async {
      final before = (await env.opportunities.watchAll().first).single;
      await env.opportunities.setStatus(
        before.opportunity.id,
        OpportunityStatus.registered,
      );
      final id = before.opportunity.id;
      await env.imports.addTo(
        id,
        ImportDraft(
          type: RecordType.opportunity,
          name: 'New name',
          organizer: 'Someone else',
          category: OpportunityCategory.workshop,
          eventCategory: EventCategory.custom,
          websiteUrl: 'https://example.com',
          details: 'New details',
          originalText: 'Second text',
          dates: [
            DraftDate(
              kind: DateKind.registration,
              title: 'Registration deadline',
              date: d('2026-04-15'),
            ),
            DraftDate(
              kind: DateKind.event,
              title: 'Event',
              date: d('2026-05-02'),
            ),
          ],
        ),
      );
      final after = (await env.opportunities.watchAll().first).single;
      final o = after.opportunity;
      expect(o.name, 'VLSI Design Conference 2026');
      expect(o.organizer, 'IEEE');
      expect(o.category, OpportunityCategory.conference);
      expect(o.status, OpportunityStatus.registered);
      expect(o.description, startsWith('Travel: mentioned'));
      // Was empty.
      expect(o.websiteUrl, 'https://example.com');
      expect(after.registrationDeadline!.date, d('2026-04-10'));
      expect(after.milestones, hasLength(4));
      final notes = await env.notes
          .watch(RecordRef(RecordType.opportunity, id))
          .first;
      expect(notes, hasLength(2));
    });

    test('adding to an event fills its empty fields', () async {
      await env.events.save(
        env.event(
          name: 'Meetup',
          category: EventCategory.meeting,
          recurrence: Recurrence.none,
          date: '2026-05-02',
        ),
        reminders: [],
        notes: 'Mine',
      );
      final ref = await env.imports.addTo('e1', draft(type: RecordType.event));
      final e = (await env.events.find('e1'))!;
      expect(e.name, 'Meetup');
      expect(e.location, 'Bengaluru');
      expect(e.startTime, t('09:30'));
      expect(await env.notes.readSingle(ref), 'Mine\n\nThe pasted text');
    });
  });

  group('screens', () {
    Future<List<OpportunityDetails>> opportunities(TestEnvironment env) async =>
        [
          for (final row in await env.db.select(env.db.opportunities).get())
            (await env.opportunities.find(row.id))!,
        ];
    Future<List<Event>> events(TestEnvironment env) =>
        env.db.select(env.db.events).get();

    Future<void> paste(WidgetTester tester, String text) async {
      await tapText(tester, 'Smart Import');
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
      await tapText(tester, 'Find details');
    }

    testWidgets('paste, check, correct and save', (tester) async {
      final env = await pumpApp(tester);
      await paste(tester, pasted);
      expect(find.text('Check the details'), findsOneWidget);
      expect(field('Name'), findsOneWidget);
      expect(find.text('VLSI Design Workshop'), findsOneWidget);
      // Nothing is saved yet.
      expect(await opportunities(env), isEmpty);

      await enter(tester, 'Name', 'My workshop');
      await tapText(tester, 'Save');
      // It opens the new record.
      expect(find.text('My workshop'), findsWidgets);
      final saved = (await opportunities(env)).single;
      expect(saved.opportunity.category, OpportunityCategory.workshop);
      expect(saved.opportunity.organizer, 'IEEE');
      expect(saved.registrationDeadline!.date, d('2026-04-01'));
      expect(saved.milestones.last.date, d('2026-04-10'));
      expect(saved.milestones.last.time, t('10:00'));
      await goBack(tester);
      expect(find.text('Paste a text to fill in the details'), findsOneWidget);
    });

    testWidgets('uses the clipboard', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': pasted} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpApp(tester);
      await tapText(tester, 'Smart Import');
      await tapText(tester, 'Paste');
      expect(find.text(pasted), findsOneWidget);
      await tapText(tester, 'Clear');
      expect(find.text(pasted), findsNothing);
    });

    testWidgets('explains why nothing was found', (tester) async {
      await pumpApp(tester);
      await tapText(tester, 'Smart Import');
      await tapText(tester, 'Find details');
      expect(find.text('Paste or type a text first'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'see you later');
      await tester.pumpAndSettle();
      await tapText(tester, 'Find details');
      expect(find.textContaining('No date, link or kind'), findsOneWidget);
    });

    testWidgets('leaving without saving keeps the text', (tester) async {
      final env = await pumpApp(tester);
      await paste(tester, pasted);
      await goBack(tester);
      expect(find.text(pasted), findsOneWidget);
      expect(await opportunities(env), isEmpty);
    });

    testWidgets('a removed date is not saved', (tester) async {
      final env = await pumpApp(tester);
      await paste(tester, pasted);
      final remove = find.byTooltip('Remove this date');
      expect(remove, findsNWidgets(2));
      await tapOn(tester, remove.last);
      expect(remove, findsOneWidget);
      await tapText(tester, 'Save');
      final saved = (await opportunities(env)).single;
      expect(saved.registrationDeadline, isNull);
      expect(saved.milestones, hasLength(1));
    });

    testWidgets('can be saved as an event', (tester) async {
      final env = await pumpApp(tester);
      await paste(tester, pasted);
      await tapOn(
        tester,
        find.descendant(
          of: find.byType(SegmentedButton<RecordType>),
          matching: find.text('Event'),
        ),
      );
      await tapText(tester, 'Save');
      final saved = (await events(env)).single;
      expect(saved.date, d('2026-04-10'));
      expect(saved.location, 'Chennai');
      expect(await opportunities(env), isEmpty);
    });

    testWidgets('asks before it saves something twice', (tester) async {
      final env = await pumpApp(tester);
      await paste(tester, pasted);
      await tapText(tester, 'Save');
      await goBack(tester);
      await paste(tester, pasted);
      expect(find.text('You may already have this'), findsOneWidget);

      await tapText(tester, 'Save');
      expect(find.text('Is this already saved?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(await opportunities(env), hasLength(1));
      expect(find.text('Check the details'), findsOneWidget);

      await tapText(tester, 'Save');
      await tapText(tester, 'Add to it');
      final only = (await opportunities(env)).single;
      expect(only.milestones, hasLength(2), reason: 'no date is doubled');
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('fits a small phone at text size $scale', (tester) async {
        await pumpApp(tester, size: const Size(320, 640), textScale: scale);
        await paste(tester, pasted);
        expect(find.text('Check the details'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final handle = tester.ensureSemantics();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  });
}
