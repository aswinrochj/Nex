import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/domain/local_date.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/core/errors/app_exception.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/milestones/domain/milestone_enums.dart';
import 'package:productivity_app/features/milestones/domain/milestone_status.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_views.dart';
import 'package:productivity_app/features/reminders/domain/reminder_defaults.dart';
import 'package:productivity_app/features/reminders/domain/reminder_spec.dart';
import 'package:productivity_app/features/search/data/search_repository.dart';

import '../support/fixtures.dart';

const _o1 = RecordRef(RecordType.opportunity, 'o1');
const _m1 = RecordRef(RecordType.milestone, 'm1');

void main() {
  late TestEnvironment env;
  setUp(() => env = TestEnvironment());

  Future<void> saveOpportunity({
    String id = 'o1',
    String name = 'Smart India Hackathon',
    List<String> team = const [],
    String? deadline,
  }) => env.opportunities.save(
    env.opportunity(id: id, name: name),
    teamMembers: team,
    registrationDeadline: deadline == null ? null : d(deadline),
  );

  Future<Map<String, int>> counts() async => {
    for (final table in env.db.allTables)
      table.actualTableName:
          (await env.db
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM ${table.actualTableName}',
                  )
                  .getSingle())
              .read<int>('n'),
  };

  group('opportunities', () {
    test('save creates, updates, and clears emptied fields', () async {
      await env.opportunities.save(
        env.opportunity().copyWith(organizer: const Value('Govt of India')),
        teamMembers: ['Asha', ' ', 'Ravi '],
        registrationDeadline: null,
      );
      var found = (await env.opportunities.find('o1'))!;
      expect(found.opportunity.organizer, 'Govt of India');
      expect(found.teamMembers.map((m) => m.name), ['Asha', 'Ravi']);

      await saveOpportunity(name: 'SIH', team: ['Ravi']);
      found = (await env.opportunities.find('o1'))!;
      expect(found.opportunity.name, 'SIH');
      expect(found.opportunity.organizer, isNull);
      expect(found.teamMembers.single.name, 'Ravi');
    });

    test('registration deadline is kept as one milestone', () async {
      await saveOpportunity(deadline: '2026-03-20');
      final first = (await env.opportunities.find('o1'))!.registrationDeadline!;
      expect(first.date, d('2026-03-20'));
      expect(
        await env.reminders.read(RecordRef(RecordType.milestone, first.id)),
        unorderedEquals(ReminderGroup.opportunityDeadline.initial),
      );

      await saveOpportunity(deadline: '2026-03-25');
      final moved = (await env.opportunities.find('o1'))!;
      expect(moved.milestones.single.id, first.id);
      expect(moved.registrationDeadline!.date, d('2026-03-25'));

      await saveOpportunity();
      expect((await env.opportunities.find('o1'))!.milestones, isEmpty);
    });

    test('status history records changes only', () async {
      await saveOpportunity();
      await env.opportunities.setStatus('o1', OpportunityStatus.registered);
      await env.opportunities.setStatus('o1', OpportunityStatus.registered);
      await saveOpportunity(); // back to interested
      final history = await env.db
          .select(env.db.opportunityStatusHistory)
          .get();
      expect(history.map((h) => h.status), [
        OpportunityStatus.interested,
        OpportunityStatus.registered,
        OpportunityStatus.interested,
      ]);
    });

    test('duplicate is a fresh, independent copy', () async {
      await saveOpportunity(team: ['Asha'], deadline: '2026-03-20');
      await env.milestones.save(
        env.milestone(state: MilestoneState.completed),
        reminders: const [ReminderSpec.minutesBefore(30)],
        notes: 'Bring laptop',
      );
      await env.notes.add(_o1, 'Theme: health');
      await env.opportunities.setStatus('o1', OpportunityStatus.submitted);

      final copyId = await env.opportunities.duplicate('o1');
      await env.opportunities.delete('o1');

      final copy = (await env.opportunities.find(copyId))!;
      expect(copy.opportunity.name, 'Smart India Hackathon (copy)');
      expect(copy.opportunity.status, OpportunityStatus.interested);
      expect(copy.teamMembers.single.name, 'Asha');
      expect(copy.milestones, hasLength(2));
      expect(
        copy.milestones.every((m) => m.state == MilestoneState.pending),
        isTrue,
      );
      final round = RecordRef(
        RecordType.milestone,
        copy.milestones.firstWhere((m) => m.title == 'Round 1').id,
      );
      expect(await env.reminders.read(round), const [
        ReminderSpec.minutesBefore(30),
      ]);
      expect(await env.notes.readSingle(round), 'Bring laptop');
      expect(
        (await env.notes.watch(RecordRef(RecordType.opportunity, copyId)).first)
            .single
            .body,
        'Theme: health',
      );
    });

    test(
      'deleting one leaves no orphans, in the database or on disk',
      () async {
        await saveOpportunity(team: ['Asha'], deadline: '2026-03-20');
        await env.milestones.save(
          env.milestone(),
          reminders: const [ReminderSpec.minutesBefore(30)],
          notes: 'Milestone note',
        );
        await env.notes.add(_o1, 'Note');
        await env.attachments.add(_o1, 'a.pdf', Stream.value([1, 2, 3]));
        expect(env.store.directory.listSync(), hasLength(1));

        await env.opportunities.delete('o1');
        await env.attachments.cleanUp();
        expect((await counts()).values.every((n) => n == 0), isTrue);
        expect(env.store.directory.listSync(), isEmpty);
      },
    );

    test('filter and sort', () async {
      await saveOpportunity(id: 'a', name: 'beta', deadline: '2026-05-01');
      await saveOpportunity(id: 'b', name: 'Alpha', deadline: '2026-04-01');
      await saveOpportunity(id: 'c', name: 'gamma', team: ['Zoya']);
      await env.opportunities.setStatus('a', OpportunityStatus.registered);
      final all = await env.opportunities.watchAll().first;
      List<String> names(OpportunityFilter filter) => [
        for (final item in filter.apply(all, d('2026-03-05')))
          item.opportunity.name,
      ];

      expect(names(const OpportunityFilter()), ['Alpha', 'beta', 'gamma']);
      expect(names(const OpportunityFilter(query: 'ZOYA')), ['gamma']);
      expect(
        names(const OpportunityFilter(status: OpportunityStatus.registered)),
        ['beta'],
      );
      expect(
        names(
          const OpportunityFilter(category: OpportunityCategory.scholarship),
        ),
        isEmpty,
      );
      expect(names(const OpportunityFilter(sort: OpportunitySort.status)), [
        'Alpha',
        'gamma',
        'beta',
      ]);
    });

    test('watching reports later changes', () async {
      await saveOpportunity();
      final names = env.opportunities
          .watch('o1')
          .map((details) => details?.opportunity.name);
      final expectation = expectLater(
        names,
        emitsInOrder(['Smart India Hackathon', 'SIH', null]),
      );
      await pumpEventQueue();
      await saveOpportunity(name: 'SIH');
      await pumpEventQueue();
      await env.opportunities.delete('o1');
      await expectation;
    });
  });

  group('milestones', () {
    setUp(saveOpportunity);

    test('any number, in date and time order', () async {
      for (var i = 0; i < 60; i++) {
        await env.milestones.save(
          env.milestone(
            id: 'm$i',
            title: '$i',
            date: '${d('2026-06-30').addDays(-i)}',
          ),
          reminders: const [],
          notes: '',
        );
      }
      final titles = (await env.opportunities.find('o1'))!.milestones
          .map((m) => m.title);
      expect(titles, [for (var i = 59; i >= 0; i--) '$i']);
    });

    test('completing and reopening tracks the time', () async {
      await env.milestones.save(env.milestone(), reminders: [], notes: '');
      await env.milestones.setState('m1', MilestoneState.completed);
      expect((await env.milestones.find('m1'))!.completedAt, env.now.toUtc());
      await env.milestones.setState('m1', MilestoneState.pending);
      expect((await env.milestones.find('m1'))!.completedAt, isNull);
    });

    test('status depends on the day', () {
      MilestoneStatus on(String today, [MilestoneState? state]) =>
          milestoneStatus(
            state ?? MilestoneState.pending,
            d('2026-04-01'),
            d(today),
          );
      expect(on('2026-03-31'), MilestoneStatus.upcoming);
      expect(on('2026-04-01'), MilestoneStatus.dueToday);
      expect(on('2026-04-02'), MilestoneStatus.missed);
      expect(
        on('2026-04-02', MilestoneState.completed),
        MilestoneStatus.completed,
      );
      expect(
        on('2026-04-02', MilestoneState.cancelled),
        MilestoneStatus.cancelled,
      );
    });

    test('unchanged reminders keep their id', () async {
      const kept = ReminderSpec.minutesBefore(60);
      const dropped = ReminderSpec.daysBefore(1, LocalTime(9, 0));
      await env.milestones.save(
        env.milestone(),
        reminders: const [kept, dropped],
        notes: '',
      );
      final before = await env.db.select(env.db.reminders).get();
      await env.reminders.replace(_m1, const [
        kept,
        ReminderSpec.minutesBefore(5),
      ]);
      final after = await env.db.select(env.db.reminders).get();
      final keptId = before.firstWhere((r) => r.amount == 60).id;
      expect(after.map((r) => r.id), contains(keptId));
      expect(after.map((r) => r.amount), unorderedEquals([60, 5]));
    });

    test('a single note is created, changed and removed', () async {
      await env.milestones.save(env.milestone(), reminders: [], notes: ' a ');
      expect(await env.notes.readSingle(_m1), 'a');
      await env.notes.writeSingle(_m1, 'b');
      expect(await env.db.select(env.db.notes).get(), hasLength(1));
      await env.notes.writeSingle(_m1, '  ');
      expect(await env.db.select(env.db.notes).get(), isEmpty);
    });
  });

  group('interviews', () {
    test('several rounds, checklist, and cascade on delete', () async {
      await env.interviews.save(env.interview(followUpOn: '2026-03-30'));
      await env.interviews.saveRound(
        env.round(id: 'r2', title: 'HR', date: '2026-03-20'),
        reminders: ReminderGroup.interview.initial,
        notes: 'Be early',
      );
      await env.interviews.saveRound(
        env.round(),
        reminders: ReminderGroup.interview.initial,
        notes: '',
      );
      await env.interviews.addChecklistItem(
        'i1',
        ChecklistKind.question,
        'Why us?',
      );
      await env.interviews.addChecklistItem(
        'i1',
        ChecklistKind.document,
        'Resume',
      );

      final details = (await env.interviews.watch('i1').first)!;
      expect(details.rounds.map((r) => r.title), ['Technical', 'HR']);
      expect(details.checklist.map((c) => c.position), [0, 1]);
      expect(details.nextRound(d('2026-03-11'))!.title, 'HR');
      await env.interviews.setChecklistItemDone(
        details.checklist.first.id,
        done: true,
      );
      expect(
        (await env.interviews.watch('i1').first)!.checklist.first.isDone,
        isTrue,
      );

      await env.interviews.delete('i1');
      expect((await counts()).values.every((n) => n == 0), isTrue);
    });

    test('the follow-up reminder comes and goes with its date', () async {
      const ref = RecordRef(RecordType.interview, 'i1');
      await env.interviews.save(env.interview(followUpOn: '2026-03-30'));
      expect(await env.reminders.read(ref), hasLength(1));
      await env.interviews.save(env.interview());
      expect(await env.reminders.read(ref), isEmpty);
    });
  });

  test('deadlines and events are saved, changed and deleted', () async {
    await env.deadlines.save(env.deadline(), reminders: [], notes: 'n');
    await env.deadlines.setStatus('d1', DeadlineStatus.completed);
    var deadline = (await env.deadlines.watch('d1').first)!;
    expect(deadline.completedAt, isNotNull);
    await env.deadlines.save(
      deadline.copyWith(status: DeadlineStatus.pending),
      reminders: [],
      notes: '',
    );
    deadline = (await env.deadlines.watch('d1').first)!;
    expect(deadline.completedAt, isNull);
    await env.events.save(
      env.event(),
      reminders: ReminderGroup.birthday.initial,
      notes: 'Likes books',
    );
    expect((await env.events.watchAll().first).single.date, d('2000-03-20'));
    await env.events.delete('e1');
    await env.deadlines.delete('d1');
    expect((await counts()).values.every((n) => n == 0), isTrue);
  });

  group('attachments', () {
    setUp(saveOpportunity);

    test('keep the name, size, checksum and content', () async {
      await env.attachments.add(
        _o1,
        '../../My résumé.PDF',
        Stream.fromIterable([
          [104, 101],
          [108, 108, 111],
        ]),
      );
      final row = (await env.attachments.watch(_o1).first).single;
      expect(row.fileName, '../../My résumé.PDF');
      expect(row.storedName, '${row.id}.pdf');
      expect(row.sizeBytes, 5);
      expect(
        row.sha256,
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
      final file = env.store.sealedFile(row.storedName);
      expect(file.parent.path, env.store.directory.path);
      expect(utf8.decode(await env.attachments.read(row)), 'hello');
      expect(latin1.decode(file.readAsBytesSync()), isNot(contains('hello')));

      await env.attachments.delete(row);
      expect(file.existsSync(), isFalse);
    });

    test('files that are too large leave nothing behind', () async {
      final chunk = List.filled(1024 * 1024, 0);
      await expectLater(
        env.attachments.add(
          _o1,
          'big.bin',
          Stream.fromIterable(Iterable.generate(51, (_) => chunk)),
        ),
        throwsA(isA<AppException>()),
      );
      expect(await env.attachments.watch(_o1).first, isEmpty);
      expect(env.store.directory.existsSync(), isFalse);
    });
  });

  test('settings have defaults and are remembered', () async {
    final initial = await env.settings.read();
    expect(initial.themeMode, ThemeMode.light);
    expect(
      initial.remindersFor(ReminderGroup.interview),
      ReminderGroup.interview.initial,
    );

    await env.settings.setThemeMode(ThemeMode.dark);
    await env.settings.setHideNotificationDetails(hide: true);
    await env.settings.setReminderDefaults(ReminderGroup.interview, const [
      ReminderSpec.daysBefore(2, LocalTime(18, 30)),
      ReminderSpec.minutesBefore(15),
    ]);
    await env.settings.setReminderDefaults(ReminderGroup.event, const []);
    final changed = await env.settings.read();
    expect(changed.themeMode, ThemeMode.dark);
    expect(changed.hideNotificationDetails, isTrue);
    expect(changed.remindersFor(ReminderGroup.interview), const [
      ReminderSpec.daysBefore(2, LocalTime(18, 30)),
      ReminderSpec.minutesBefore(15),
    ]);
    expect(changed.remindersFor(ReminderGroup.event), isEmpty);
  });

  test('search covers names, people, milestones and notes', () async {
    await saveOpportunity(team: ['Zoya']);
    await env.milestones.save(
      env.milestone(title: 'Prototype demo'),
      reminders: [],
      notes: 'Carry 100% charged battery',
    );
    await env.interviews.save(env.interview());
    await env.interviews.saveRound(env.round(), reminders: [], notes: 'graphs');
    await env.events.save(env.event(), reminders: [], notes: '');
    await env.deadlines.save(env.deadline(), reminders: [], notes: '');
    final search = DriftSearchRepository(env.db);
    Future<List<String>> find(String query) async => [
      for (final hit in await search.search(query)) '${hit.opens}',
    ];

    expect(await find('smart'), ['opportunity:o1']);
    expect(await find('ZOYA'), ['opportunity:o1']);
    expect(await find('prototype'), ['opportunity:o1']);
    expect(await find('charged'), ['opportunity:o1']);
    expect(await find('acme'), ['interview:i1']);
    expect(await find('graphs'), ['interview:i1']);
    expect(await find('asha'), ['event:e1']);
    expect(await find('lab'), ['deadline:d1']);
    expect(await find('100%'), ['opportunity:o1']);
    expect(await find('%'), ['opportunity:o1'], reason: 'not a wildcard');
    expect(await find('_'), isEmpty);
    expect(await find("'; DROP TABLE events; --"), isEmpty);
    expect(await find('  '), isEmpty);
  });
}
