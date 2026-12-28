import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../deadlines/domain/deadline_enums.dart';
import '../../events/data/event_repository.dart';
import '../../interviews/domain/interview_enums.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';
import '../domain/analytics.dart';

abstract interface class AnalyticsRepository {
  Stream<Analytics> watch(LocalDate today);
}

class DriftAnalyticsRepository implements AnalyticsRepository {
  DriftAnalyticsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<Analytics> watch(LocalDate today) => _db.watchTables([
    _db.opportunities,
    _db.opportunityStatusHistory,
    _db.milestones,
    _db.interviews,
    _db.interviewRounds,
    _db.events,
    _db.deadlines,
  ], () => _load(today));

  Future<Analytics> _load(LocalDate today) async {
    final opportunities = await _db.select(_db.opportunities).get();
    // rowid breaks ties between changes made in the same millisecond.
    final history =
        await (_db.select(_db.opportunityStatusHistory)..orderBy([
              (t) => OrderingTerm.asc(t.changedAt),
              (t) => OrderingTerm.asc(t.rowId),
            ]))
            .get();
    final interviews = await _db.select(_db.interviews).get();
    final rounds = await _db.select(_db.interviewRounds).get();
    final milestones = await _db.select(_db.milestones).get();
    final deadlines = await _db.select(_db.deadlines).get();
    final events = await _db.select(_db.events).get();

    final statuses = <String, List<OpportunityStatus>>{};
    for (final change in history) {
      statuses.putIfAbsent(change.opportunityId, () => []).add(change.status);
    }
    final abandoned = {
      for (final o in opportunities)
        if (o.status.isAbandoned) o.id,
    };
    final closed = {
      for (final i in interviews)
        if (i.status == InterviewStatus.rejected) i.id,
    };

    return Analytics(
      opportunities: [
        for (final o in opportunities)
          (
            category: o.category,
            status: o.status,
            stage: stageReached(statuses[o.id] ?? [o.status]),
            startedOn: o.registeredOn ?? LocalDate.of(o.createdAt.toLocal()),
          ),
      ],
      interviewStatuses: [for (final i in interviews) i.status],
      rounds: [
        for (final r in rounds)
          (kind: r.kind, state: r.state, outcome: r.outcome, date: r.date),
      ],
      upcoming:
          milestones
              .where(
                (m) =>
                    m.state == MilestoneState.pending &&
                    m.date >= today &&
                    !abandoned.contains(m.opportunityId),
              )
              .length +
          rounds
              .where(
                (r) =>
                    r.state == RoundState.scheduled &&
                    r.date >= today &&
                    !closed.contains(r.interviewId),
              )
              .length +
          deadlines.where((d) => d.status.isOpen && d.date >= today).length +
          events.where((e) => e.rule.nextOnOrAfter(today) != null).length,
      completed:
          milestones.where((m) => m.state == MilestoneState.completed).length +
          rounds.where((r) => r.state == RoundState.completed).length +
          deadlines.where((d) => d.status == DeadlineStatus.completed).length +
          events.where((e) => eventIsOver(e.date, e.recurrence, today)).length,
    );
  }
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => DriftAnalyticsRepository(ref.watch(databaseProvider)),
);

final analyticsProvider = StreamProvider.autoDispose<Analytics>(
  (ref) =>
      ref.watch(analyticsRepositoryProvider).watch(ref.watch(todayProvider)),
);
