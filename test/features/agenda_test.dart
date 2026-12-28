import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/agenda/domain/agenda_item.dart';
import 'package:productivity_app/features/calendar/domain/calendar_view.dart';
import 'package:productivity_app/features/dashboard/domain/dashboard_agenda.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/milestones/domain/milestone_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';

import '../support/fixtures.dart';

void main() {
  late TestEnvironment env;
  setUp(() async {
    env = TestEnvironment(); // 5 March 2026, 08:00
    await env.opportunities.save(
      env.opportunity(),
      teamMembers: [],
      registrationDeadline: d('2026-03-08'),
    );
    await env.milestones.save(
      env.milestone(
        category: MilestoneCategory.resultAnnouncement,
        title: 'Results',
        date: '2026-03-12',
      ),
      reminders: [],
      notes: '',
    );
    await env.interviews.save(env.interview(followUpOn: '2026-03-25'));
    await env.interviews.saveRound(env.round(), reminders: [], notes: '');
    await env.events.save(env.event(), reminders: [], notes: '');
    await env.deadlines.save(env.deadline(), reminders: [], notes: '');
  });

  Future<List<String>> titles(String from, String to) async => [
    for (final item in await env.agenda.load((from: d(from), to: d(to))))
      '${item.date} ${item.title}',
  ];

  test('every kind of record appears on its date', () async {
    expect(await titles('2026-03-01', '2026-03-31'), [
      '2026-03-08 Registration deadline',
      '2026-03-10 Technical',
      '2026-03-12 Results',
      '2026-03-15 Lab report',
      "2026-03-20 Asha's birthday",
      '2026-03-25 Follow up',
    ]);
  });

  test('both ends of the range are included', () async {
    expect(await titles('2026-03-08', '2026-03-10'), hasLength(2));
    expect(await titles('2026-03-09', '2026-03-09'), isEmpty);
  });

  test('withdrawing hides pending milestones but not completed ones', () async {
    await env.milestones.setState('m1', MilestoneState.completed);
    await env.opportunities.setStatus('o1', OpportunityStatus.withdrawn);
    final items = await env.agenda.load((
      from: d('2026-03-01'),
      to: d('2026-03-13'),
    ));
    final byTitle = {for (final i in items) i.title: i};
    expect(byTitle['Registration deadline']!.isCancelled, isTrue);
    expect(byTitle['Results']!.isDone, isTrue);
  });

  group('dashboard', () {
    Future<DashboardAgenda> load() async => DashboardAgenda.from(
      await env.agenda.load((from: d('2026-02-03'), to: d('2027-03-05'))),
      env.now,
    );
    List<String> names(List<AgendaItem> items) => [
      for (final item in items) item.title,
    ];

    test('shows each item once, in the section that fits', () async {
      final agenda = await load();
      expect(agenda.next!.title, 'Registration deadline');
      expect(agenda.nextInterview!.title, 'Technical');
      expect(names(agenda.deadlines), ['Lab report']);
      expect(names(agenda.announcements), ['Results']);
      expect(names(agenda.comingUp), ["Asha's birthday", 'Follow up']);
      expect(agenda.overdue, isEmpty);
      expect(agenda.deadlinesThisWeek, 1);
    });

    test('overdue holds missed deadlines, not past events', () async {
      env.now = DateTime(2026, 3, 21, 8);
      final agenda = await load();
      expect(names(agenda.overdue), ['Registration deadline', 'Lab report']);
      expect(agenda.next!.title, 'Follow up');
    });

    test('an interview is no longer next once its time has passed', () async {
      env.now = DateTime(2026, 3, 10, 14, 59);
      expect((await load()).next!.title, 'Technical');
      env.now = DateTime(2026, 3, 10, 15, 1);
      expect((await load()).next!.title, 'Results');
    });

    test('a daily event does not crowd out the rest', () async {
      await env.events.save(
        env.event(
          id: 'daily',
          name: 'Standup',
          category: EventCategory.meeting,
          recurrence: Recurrence.daily,
          date: '2026-03-01',
        ),
        reminders: [],
        notes: '',
      );
      final agenda = await load();
      final all = [...agenda.today, ...agenda.comingUp, agenda.next!];
      expect(names(all).where((n) => n == 'Standup'), hasLength(1));
      expect(names(agenda.comingUp), contains('Follow up'));
    });

    test('recently completed', () async {
      await env.deadlines.setStatus('d1', DeadlineStatus.completed);
      expect(names((await load()).recentlyCompleted), ['Lab report']);
    });
  });

  test('calendar ranges', () {
    final month = CalendarMode.month.range(d('2026-03-15'));
    expect((month.from, month.to), (d('2026-02-23'), d('2026-04-05')));
    final week = CalendarMode.week.range(d('2026-03-08'));
    expect((week.from, week.to), (d('2026-03-02'), d('2026-03-08')));
    expect(CalendarMode.month.move(d('2026-01-31'), 1), d('2026-02-28'));
    expect(CalendarMode.week.move(d('2026-01-01'), -1), d('2025-12-25'));
  });
}
