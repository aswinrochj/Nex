import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/analytics/data/analytics_repository.dart';
import 'package:productivity_app/features/analytics/domain/analytics.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';

import '../support/fixtures.dart';

void main() {
  late TestEnvironment env;
  setUp(() => env = TestEnvironment());

  Future<Analytics> load() =>
      DriftAnalyticsRepository(env.db).watch(d('2026-03-05')).first;

  Future<void> add(
    String id,
    List<OpportunityStatus> statuses, {
    String? registeredOn,
  }) async {
    await env.opportunities.save(
      env.opportunity(
        id: id,
        status: statuses.first,
        registeredOn: registeredOn == null ? null : d(registeredOn),
      ),
      teamMembers: [],
      registrationDeadline: null,
    );
    for (final status in statuses.skip(1)) {
      await env.opportunities.setStatus(id, status);
    }
  }

  test('without data there are no rates', () async {
    final a = await load();
    expect(a.isEmpty, isTrue);
    expect(a.shortlistingRate.value, isNull);
    expect(a.selectionRate.value, isNull);
    expect(a.winningRate.value, isNull);
  });

  test('counts how far each opportunity got', () async {
    await add('pending', [OpportunityStatus.registered]);
    await add('idea', [OpportunityStatus.interested]);
    await add('shortlistedThenRejected', [
      OpportunityStatus.submitted,
      OpportunityStatus.shortlisted,
      OpportunityStatus.rejected,
    ]);
    await add('rejected', [
      OpportunityStatus.submitted,
      OpportunityStatus.rejected,
    ]);
    await add('winner', [
      OpportunityStatus.registered,
      OpportunityStatus.winner,
    ]);
    final a = await load();

    expect(a.total, 5);
    expect(a.registered, 4);
    expect(a.submitted, 3);
    expect(a.shortlisted, 2);
    expect(a.selected, 1);
    expect(a.winners, 1);
    expect(a.rejected, 2);
    expect(a.active, 2);

    // Neither "pending" nor "idea" counts as rejected.
    expect((a.shortlistingRate.count, a.shortlistingRate.outOf), (2, 3));
    expect((a.selectionRate.count, a.selectionRate.outOf), (1, 3));
    expect((a.winningRate.count, a.winningRate.outOf), (1, 3));
  });

  test('a corrected mistake does not count', () {
    expect(
      stageReached([
        OpportunityStatus.submitted,
        OpportunityStatus.winner,
        OpportunityStatus.submitted,
      ]),
      Stage.submitted,
    );
    expect(
      stageReached([
        OpportunityStatus.shortlisted,
        OpportunityStatus.rejected,
        OpportunityStatus.withdrawn,
      ]),
      Stage.shortlisted,
    );
    expect(stageReached([OpportunityStatus.withdrawn]), Stage.interested);
  });

  test('participation by month and year', () async {
    await add('a', [OpportunityStatus.registered], registeredOn: '2025-12-31');
    await add('b', [OpportunityStatus.registered], registeredOn: '2026-01-01');
    await add('c', [OpportunityStatus.submitted], registeredOn: '2026-01-20');
    await add('d', [OpportunityStatus.interested], registeredOn: '2026-01-20');
    final a = await load();
    expect(a.participationIn(2026), [2, ...List.filled(11, 0)]);
    expect(a.participationByYear, {2025: 1, 2026: 2});
    expect(a.years(2026), [2026, 2025]);
    expect(a.byCategory, {OpportunityCategory.hackathon: 4});
  });

  test('interviews and assessments', () async {
    Future<void> round(
      String id,
      RoundKind kind,
      RoundState state, [
      RoundOutcome outcome = RoundOutcome.pending,
    ]) => env.interviews.saveRound(
      env.round(id: id, kind: kind, state: state, outcome: outcome),
      reminders: [],
      notes: '',
    );
    await env.interviews.save(env.interview());
    await env.interviews.save(
      env.interview(id: 'i2', status: InterviewStatus.selected),
    );
    await env.interviews.save(
      env.interview(id: 'i3', status: InterviewStatus.rejected),
    );
    await round('1', RoundKind.interview, RoundState.scheduled);
    await round(
      '2',
      RoundKind.interview,
      RoundState.completed,
      RoundOutcome.passed,
    );
    await round('3', RoundKind.interview, RoundState.cancelled);
    await round(
      '4',
      RoundKind.assessment,
      RoundState.completed,
      RoundOutcome.failed,
    );
    final a = await load();
    expect(a.applications, 3);
    expect(a.interviewsScheduled, 1);
    expect(a.interviewsAttended, 1);
    expect(a.assessmentsCompleted, 1);
    expect(a.interviewSelections, 1);
    expect(a.interviewRejections, 1);
    expect(a.roundResultsIn(2026)[2], (passed: 1, failed: 1));
  });

  test('upcoming and completed activities', () async {
    await env.deadlines.save(env.deadline(), reminders: [], notes: '');
    await env.deadlines.save(
      env.deadline(id: 'd2', status: DeadlineStatus.completed),
      reminders: [],
      notes: '',
    );
    await env.deadlines.save(
      env.deadline(id: 'overdue', date: '2026-01-01'),
      reminders: [],
      notes: '',
    );
    await env.events.save(env.event(), reminders: [], notes: '');
    await env.events.save(
      env.event(id: 'e2', recurrence: Recurrence.none, date: '2026-03-01'),
      reminders: [],
      notes: '',
    );
    final a = await load();
    expect(a.upcoming, 2, reason: 'one deadline and one birthday');
    expect(a.completed, 2, reason: 'one deadline and one past event');
  });
}
