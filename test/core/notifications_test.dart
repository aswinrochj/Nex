import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/domain/local_date.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/core/notifications/notification_scheduler.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/milestones/domain/milestone_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/reminders/domain/reminder_defaults.dart';
import 'package:productivity_app/features/reminders/domain/reminder_spec.dart';

import '../support/fixtures.dart';

const _nine = LocalTime(9, 0);

void main() {
  late TestEnvironment env;
  setUp(() => env = TestEnvironment()); // 5 March 2026, 08:00

  List<String> times() => [
    for (final r in env.gateway.scheduled.values)
      r.fireAt.toIso8601String().substring(0, 16),
  ]..sort();

  Future<void> saveDeadline({
    String date = '2026-03-15',
    List<ReminderSpec>? reminders,
  }) => env.deadlines.save(
    env.deadline(date: date),
    reminders: reminders ?? ReminderGroup.deadline.initial,
    notes: '',
  );

  group('default reminders', () {
    test('registration deadline: four days before and on the day', () async {
      await env.opportunities.save(
        env.opportunity(),
        teamMembers: [],
        registrationDeadline: d('2026-03-20'),
      );
      await env.scheduler.sync();
      expect(times(), ['2026-03-16T09:00', '2026-03-20T09:00']);
    });

    test('shortlisting and results: on the day', () {
      for (final category in [
        MilestoneCategory.shortlisting,
        MilestoneCategory.resultAnnouncement,
      ]) {
        expect(ReminderGroup.forMilestone(category).initial, const [
          ReminderSpec.daysBefore(0, _nine),
        ]);
      }
    });

    test('interview: one day and one hour before', () async {
      await env.interviews.save(env.interview());
      await env.interviews.saveRound(
        env.round(), // 10 March, 15:00
        reminders: ReminderGroup.interview.initial,
        notes: '',
      );
      await env.scheduler.sync();
      expect(times(), ['2026-03-09T09:00', '2026-03-10T14:00']);
      final exact = {
        for (final r in env.gateway.scheduled.values) r.fireAt.hour: r.exact,
      };
      expect(exact, {9: false, 14: true}, reason: 'exact only when needed');
    });

    test('birthday: the day before and that morning, every year', () async {
      await env.events.save(
        env.event(),
        reminders: ReminderGroup.birthday.initial,
        notes: '',
      );
      await env.scheduler.sync();
      expect(times(), [
        '2026-03-19T09:00',
        '2026-03-20T09:00',
        '2027-03-19T09:00',
        '2027-03-20T09:00',
      ]);
    });

    test('deadline: four days before, one day before, on the day', () async {
      await saveDeadline();
      await env.scheduler.sync();
      expect(times(), [
        '2026-03-11T09:00',
        '2026-03-14T09:00',
        '2026-03-15T09:00',
      ]);
    });
  });

  test('nothing is scheduled in the past', () async {
    env.now = DateTime(2026, 3, 14, 9);
    await saveDeadline();
    await env.scheduler.sync();
    expect(times(), ['2026-03-15T09:00'], reason: '9:00 today is not future');
  });

  test('syncing again changes nothing', () async {
    await saveDeadline();
    await env.scheduler.sync();
    final ids = env.gateway.scheduled.keys.toSet();
    final calls = env.gateway.scheduleCalls;
    final status = await env.scheduler.sync();
    expect(env.gateway.scheduleCalls, calls);
    expect(env.gateway.scheduled.keys.toSet(), ids);
    expect(status.scheduled, 3);
  });

  test('simultaneous syncs do not create duplicates', () async {
    await saveDeadline();
    await Future.wait([for (var i = 0; i < 5; i++) env.scheduler.sync()]);
    expect(env.gateway.scheduled, hasLength(3));
  });

  test('moving the date moves the notifications', () async {
    await saveDeadline();
    await env.scheduler.sync();
    await saveDeadline(date: '2026-03-25');
    await env.scheduler.sync();
    expect(times(), [
      '2026-03-21T09:00',
      '2026-03-24T09:00',
      '2026-03-25T09:00',
    ]);
  });

  test('renaming updates the text and keeps the id', () async {
    await saveDeadline(reminders: const [ReminderSpec.daysBefore(0, _nine)]);
    await env.scheduler.sync();
    final id = env.gateway.scheduled.keys.single;
    await env.deadlines.save(
      env.deadline(title: 'Physics lab report'),
      reminders: const [ReminderSpec.daysBefore(0, _nine)],
      notes: '',
    );
    await env.scheduler.sync();
    expect(env.gateway.scheduled.keys.single, id);
    expect(env.gateway.scheduled[id]!.title, 'Physics lab report');
    expect(env.gateway.scheduled[id]!.payload, 'deadline:d1');
  });

  test('deleting a record cancels its notifications', () async {
    await saveDeadline();
    await env.scheduler.sync();
    await env.deadlines.delete('d1');
    await env.scheduler.sync();
    expect(env.gateway.scheduled, isEmpty);
    expect(await env.db.select(env.db.scheduledNotifications).get(), isEmpty);
  });

  test('finished and abandoned records are silent', () async {
    await saveDeadline();
    await env.deadlines.setStatus('d1', DeadlineStatus.completed);
    await env.opportunities.save(
      env.opportunity(status: OpportunityStatus.withdrawn),
      teamMembers: [],
      registrationDeadline: d('2026-03-20'),
    );
    await env.interviews.save(
      env.interview(status: InterviewStatus.rejected, followUpOn: '2026-03-20'),
    );
    await env.interviews.saveRound(
      env.round(),
      reminders: ReminderGroup.interview.initial,
      notes: '',
    );
    await env.scheduler.sync();
    expect(env.gateway.scheduled, isEmpty);

    await env.deadlines.setStatus('d1', DeadlineStatus.pending);
    await env.scheduler.sync();
    expect(env.gateway.scheduled, hasLength(3));
  });

  test('a delivered notification stays visible; a late one waits', () async {
    await saveDeadline(
      reminders: const [
        ReminderSpec.daysBefore(1, _nine),
        ReminderSpec.daysBefore(0, _nine),
      ],
    );
    await env.scheduler.sync();
    env.now = DateTime(2026, 3, 14, 9, 5);

    // Due five minutes ago, but Android has not shown it yet.
    await env.scheduler.sync();
    expect(env.gateway.scheduled, hasLength(2));
    expect(env.gateway.cancelled, isEmpty);

    env.gateway.deliver(env.now);
    await env.scheduler.sync();
    expect(env.gateway.cancelled, isEmpty, reason: 'it would vanish');
    expect(
      await env.db.select(env.db.scheduledNotifications).get(),
      hasLength(1),
    );
  });

  test('moving a time into the past cancels the later alarm', () async {
    Future<void> save(String time) => env.events.save(
      env
          .event(date: '2026-03-05', recurrence: Recurrence.none)
          .copyWith(startTime: Value(t(time))),
      reminders: const [ReminderSpec.minutesBefore(0)],
      notes: '',
    );
    await save('18:00');
    await env.scheduler.sync();
    expect(times(), ['2026-03-05T18:00']);
    await save('07:00'); // It is 08:00.
    await env.scheduler.sync();
    expect(env.gateway.scheduled, isEmpty);
  });

  test('a time zone change leaves no alarm for a time now past', () async {
    await saveDeadline(reminders: const [ReminderSpec.daysBefore(0, _nine)]);
    await env.scheduler.sync();
    // The clock jumps ahead of a reminder that has not been delivered.
    env
      ..gateway.zone = 'Pacific/Auckland'
      ..gateway.offset = const Duration(hours: -13)
      ..now = DateTime(2026, 3, 14, 21);
    await env.scheduler.sync();
    expect(env.gateway.scheduled, isEmpty);
  });

  test('a late notification for a deleted record is cancelled', () async {
    await saveDeadline(reminders: const [ReminderSpec.daysBefore(1, _nine)]);
    await env.scheduler.sync();
    env.now = DateTime(2026, 3, 14, 9, 5);
    await env.deadlines.delete('d1');
    await env.scheduler.sync();
    expect(env.gateway.scheduled, isEmpty);
  });

  test('alarms dropped by the system are restored', () async {
    await saveDeadline();
    await env.scheduler.sync();
    env.gateway.scheduled.clear();
    await env.scheduler.sync();
    expect(env.gateway.scheduled, hasLength(3));

    // With force, even those Android claims to have are handed over again.
    final calls = env.gateway.scheduleCalls;
    await env.scheduler.sync(force: true);
    expect(env.gateway.scheduleCalls, calls + 3);
  });

  test('a new time zone schedules everything again', () async {
    await saveDeadline();
    await env.scheduler.sync();
    final calls = env.gateway.scheduleCalls;
    env.gateway.zone = 'Europe/London';
    await env.scheduler.sync();
    expect(env.gateway.scheduleCalls, calls + 3);
    expect(env.gateway.scheduled, hasLength(3));
  });

  group('exact alarms', () {
    setUp(() async {
      await env.interviews.save(env.interview());
      await env.interviews.saveRound(
        env.round(),
        reminders: const [ReminderSpec.minutesBefore(60)],
        notes: '',
      );
    });

    test('fall back to inexact without permission, and recover', () async {
      env.gateway.allowed = (notifications: true, exactAlarms: false);
      await env.scheduler.sync();
      expect(env.gateway.scheduled.values.single.exact, isFalse);
      env.gateway.allowed = (notifications: true, exactAlarms: true);
      await env.scheduler.sync();
      expect(env.gateway.scheduled.values.single.exact, isTrue);
    });

    test('fall back if permission is withdrawn at the last moment', () async {
      env.gateway.rejectExact = true;
      final status = await env.scheduler.sync();
      expect(env.gateway.scheduled.values.single.exact, isFalse);
      expect(status.error, isNull);
    });
  });

  test('failures are reported, and repaired by the next sync', () async {
    await saveDeadline();
    env.gateway.rejectAll = true;
    final failed = await env.scheduler.sync();
    expect(failed.scheduled, 0);
    expect(failed.error, contains('3 of 3'));
    env.gateway.rejectAll = false;
    final repaired = await env.scheduler.sync();
    expect(repaired.error, isNull);
    expect(env.gateway.scheduled, hasLength(3));
  });

  test('stays below the alarm limit, nearest first', () async {
    await env.events.save(
      env
          .event(date: '2026-03-01', recurrence: Recurrence.daily)
          .copyWith(startTime: const Value(LocalTime(12, 0))),
      reminders: const [ReminderSpec.minutesBefore(0)],
      notes: '',
    );
    final status = await env.scheduler.sync();
    expect(env.gateway.scheduled, hasLength(NotificationScheduler.maxPending));
    expect(status.waiting, greaterThan(0));
    expect(times().first, '2026-03-05T12:00');
  });

  test('a fixed-date reminder on a repeating event fires once', () async {
    await env.events.save(
      env.event(),
      reminders: [ReminderSpec.absolute(d('2026-03-10'), _nine)],
      notes: '',
    );
    await env.scheduler.sync();
    expect(times(), ['2026-03-10T09:00']);
  });

  test('details can be hidden', () async {
    await saveDeadline();
    await env.settings.setHideNotificationDetails(hide: true);
    await env.scheduler.sync();
    for (final request in env.gateway.scheduled.values) {
      expect('${request.title} ${request.body}', isNot(contains('Lab')));
      expect('${request.title} ${request.body}', isNot(contains('Assign')));
    }
  });

  test('minutes before midnight fall on the previous day', () {
    expect(
      const ReminderSpec.minutesBefore(60).fireAt(d('2026-03-01'), t('00:30')),
      DateTime(2026, 2, 28, 23, 30),
    );
    expect(
      const ReminderSpec.minutesBefore(60).fireAt(d('2026-03-01'), null),
      isNull,
    );
  });

  test('payload opens the parent record', () async {
    await env.opportunities.save(
      env.opportunity(),
      teamMembers: [],
      registrationDeadline: d('2026-03-20'),
    );
    await env.scheduler.sync();
    expect(
      RecordRef.tryParse(env.gateway.scheduled.values.first.payload),
      const RecordRef(RecordType.opportunity, 'o1'),
    );
  });
}
