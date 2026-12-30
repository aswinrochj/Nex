import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/notifications/notification_scheduler.dart';
import 'package:productivity_app/core/utilities/formats.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/events/domain/repeating_alert.dart';
import 'package:productivity_app/features/reminders/domain/reminder_defaults.dart';
import 'package:productivity_app/features/reminders/domain/reminder_spec.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

// Bit 0 is Monday.
const _wednesday = 1 << 2;
const _saturday = 1 << 5;

final _nine = formatTime(t('09:00'));

void main() {
  test('the first day is today or the next chosen weekday', () {
    final thursday = d('2026-03-05');
    expect(firstAlertDay(thursday, 0), thursday);
    expect(firstAlertDay(thursday, 1 << 3), thursday);
    expect(firstAlertDay(thursday, _wednesday | _saturday), d('2026-03-07'));
    expect(firstAlertDay(thursday, _wednesday), d('2026-03-11'));
  });

  test('the next one is the one that has not started', () {
    final env = TestEnvironment();
    final daily = env.event(
      category: EventCategory.contest,
      date: '2026-03-01',
      recurrence: Recurrence.daily,
      time: '20:00',
    );
    expect(daily.nextAfter(DateTime(2026, 3, 5, 19, 59)), d('2026-03-05'));
    expect(daily.nextAfter(DateTime(2026, 3, 5, 20)), d('2026-03-06'));
  });

  test('a contest on Wednesday and Saturday alerts on those days', () async {
    final env = TestEnvironment();
    await env.events.save(
      env
          .event(
            name: 'Coding contest',
            category: EventCategory.contest,
            date: '2026-03-07',
            recurrence: Recurrence.weekly,
            time: '20:00',
          )
          .copyWith(recurrenceWeekdays: _wednesday | _saturday),
      reminders: ReminderGroup.contest.initial,
      notes: '',
    );
    await env.scheduler.sync();
    final times = [for (final r in env.gateway.scheduled.values) r.fireAt]
      ..sort();
    expect(times.take(5), [
      DateTime(2026, 3, 7, 19, 45),
      DateTime(2026, 3, 7, 20),
      DateTime(2026, 3, 11, 19, 45),
      DateTime(2026, 3, 11, 20),
      DateTime(2026, 3, 14, 19, 45),
    ]);
    expect(times.map((time) => time.weekday).toSet(), {
      DateTime.wednesday,
      DateTime.saturday,
    });
    expect(env.gateway.scheduled.values.every((r) => r.exact), isTrue);
  });

  test('daily alerts leave room for a reminder that is far away', () async {
    final env = TestEnvironment();
    for (var i = 0; i < 4; i++) {
      await env.events.save(
        env.event(
          id: 'daily$i',
          category: EventCategory.contest,
          date: '2026-03-01',
          recurrence: Recurrence.daily,
          time: '20:00',
        ),
        reminders: ReminderGroup.contest.initial,
        notes: '',
      );
    }
    await env.deadlines.save(
      env.deadline(date: '2026-12-01'),
      reminders: const [ReminderSpec.minutesBefore(0)],
      notes: '',
    );
    await env.deadlines.save(
      env.deadline(id: 'd2', title: 'Renew passport', date: '2026-12-01'),
      reminders: [ReminderSpec.daysBefore(1, t('09:00'))],
      notes: '',
    );
    final status = await env.scheduler.sync();
    expect(env.gateway.scheduled, hasLength(NotificationScheduler.maxPending));
    expect(status.waiting, greaterThan(0));
    expect(
      env.gateway.scheduled.values.map((r) => r.title),
      contains('Renew passport'),
    );
    // Nothing changes when nothing has changed.
    final calls = env.gateway.scheduleCalls;
    await env.scheduler.sync();
    expect(env.gateway.scheduleCalls, calls);
  });

  testWidgets('a weekly alert is added and listed', (tester) async {
    final env = await pumpApp(tester); // Thursday, 5 March 2026, 8:00
    await tapText(tester, 'Daily and weekly alerts');
    expect(find.text('No alerts yet'), findsOneWidget);
    await tapText(tester, 'Add alert');
    await enter(tester, 'Name', 'Coding contest');
    await tapText(tester, 'Save');
    expect(find.text('Choose at least one day'), findsOneWidget);
    expect(find.text('Start time is required'), findsOneWidget);

    await tapText(tester, 'Wed');
    await tapText(tester, 'Sat');
    await tapText(tester, 'Start time');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');

    expect(find.text('Weekly on Wed, Sat at $_nine'), findsOneWidget);
    expect(find.text('In 2 days'), findsOneWidget);
    final event = (await env.db.select(env.db.events).get()).single;
    expect(event.category, EventCategory.contest);
    expect(event.date, d('2026-03-07'));
    expect(event.recurrenceWeekdays, _wednesday | _saturday);
    expect(await env.db.select(env.db.reminders).get(), hasLength(2));

    await tapText(tester, 'Coding contest');
    expect(find.byTooltip('Edit'), findsOneWidget);
  });

  testWidgets('a daily alert needs no weekday', (tester) async {
    final env = await pumpApp(tester);
    await tapText(tester, 'Daily and weekly alerts');
    await tapText(tester, 'Add alert');
    await enter(tester, 'Name', 'Practice');
    await tapText(tester, 'Every day');
    expect(find.byType(FilterChip), findsNothing);
    await tapText(tester, 'Start time');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expect(find.text('Daily at $_nine'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    final event = (await env.db.select(env.db.events).get()).single;
    expect(event.recurrence, Recurrence.daily);
    expect(event.recurrenceWeekdays, 0);
  });
}
