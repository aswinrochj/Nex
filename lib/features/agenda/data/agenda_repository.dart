import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../deadlines/domain/deadline_enums.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/event_enums.dart';
import '../../interviews/domain/interview_enums.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../domain/agenda_item.dart';

/// An inclusive range of dates.
typedef DateRange = ({LocalDate from, LocalDate to});

abstract interface class AgendaRepository {
  Stream<List<AgendaItem>> watch(DateRange range);
  Future<List<AgendaItem>> load(DateRange range);

  /// Describes the records with the given references, whatever their dates.
  Future<Map<RecordRef, ReminderSubject>> subjects(Iterable<RecordRef> refs);
}

class DriftAgendaRepository implements AgendaRepository {
  DriftAgendaRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<AgendaItem>> watch(DateRange range) => _db.watchTables([
    _db.opportunities,
    _db.milestones,
    _db.interviews,
    _db.interviewRounds,
    _db.events,
    _db.deadlines,
  ], () => load(range));

  @override
  Future<List<AgendaItem>> load(DateRange range) async {
    final (:from, :to) = range;
    // ISO dates sort as text, so this compares them correctly.
    Expression<bool> inRange(Expression<String> date) =>
        date.isBetweenValues('$from', '$to');

    final milestones = await (_db.select(_db.milestones).join([
      innerJoin(
        _db.opportunities,
        _db.opportunities.id.equalsExp(_db.milestones.opportunityId),
      ),
    ])..where(inRange(_db.milestones.date))).get();
    final rounds = await (_db.select(_db.interviewRounds).join([
      innerJoin(
        _db.interviews,
        _db.interviews.id.equalsExp(_db.interviewRounds.interviewId),
      ),
    ])..where(inRange(_db.interviewRounds.date))).get();
    final followUps = await (_db.select(
      _db.interviews,
    )..where((t) => inRange(t.followUpOn))).get();
    final deadlines = await (_db.select(
      _db.deadlines,
    )..where((t) => inRange(t.date))).get();
    // Recurring events may have started long before the range.
    final events = await (_db.select(
      _db.events,
    )..where((t) => t.date.isSmallerOrEqualValue('$to'))).get();

    return [
      for (final row in milestones)
        _milestone(
          row.readTable(_db.milestones),
          row.readTable(_db.opportunities),
        ),
      for (final row in rounds)
        _round(
          row.readTable(_db.interviewRounds),
          row.readTable(_db.interviews),
        ),
      for (final interview in followUps) _followUp(interview),
      for (final deadline in deadlines) _deadline(deadline),
      for (final event in events)
        for (final date in event.rule.between(from, to)) _event(event, date),
    ]..sort(AgendaItem.compare);
  }

  @override
  Future<Map<RecordRef, ReminderSubject>> subjects(
    Iterable<RecordRef> refs,
  ) async {
    Set<String> ids(RecordType type) => {
      for (final ref in refs)
        if (ref.type == type) ref.id,
    };
    if (refs.isEmpty) return const {};

    final opportunities = await (_db.select(
      _db.opportunities,
    )..where((t) => t.id.isIn(ids(RecordType.opportunity)))).get();
    final interviews = await (_db.select(
      _db.interviews,
    )..where((t) => t.id.isIn(ids(RecordType.interview)))).get();
    final milestones = await (_db.select(_db.milestones).join([
      innerJoin(
        _db.opportunities,
        _db.opportunities.id.equalsExp(_db.milestones.opportunityId),
      ),
    ])..where(_db.milestones.id.isIn(ids(RecordType.milestone)))).get();
    final rounds = await (_db.select(_db.interviewRounds).join([
      innerJoin(
        _db.interviews,
        _db.interviews.id.equalsExp(_db.interviewRounds.interviewId),
      ),
    ])..where(_db.interviewRounds.id.isIn(ids(RecordType.round)))).get();
    final events = await (_db.select(
      _db.events,
    )..where((t) => t.id.isIn(ids(RecordType.event)))).get();
    final deadlines = await (_db.select(
      _db.deadlines,
    )..where((t) => t.id.isIn(ids(RecordType.deadline)))).get();

    final items = [
      for (final row in milestones)
        _milestone(
          row.readTable(_db.milestones),
          row.readTable(_db.opportunities),
        ),
      for (final row in rounds)
        _round(
          row.readTable(_db.interviewRounds),
          row.readTable(_db.interviews),
        ),
      for (final event in events) _event(event, event.date),
      for (final deadline in deadlines) _deadline(deadline),
    ];
    return {
      for (final item in items) item.ref: ReminderSubject.of(item),
      for (final o in opportunities)
        RecordRef(RecordType.opportunity, o.id): ReminderSubject(
          title: o.name,
          context: o.category.label,
          opens: RecordRef(RecordType.opportunity, o.id),
          isActive: !o.status.isAbandoned,
        ),
      for (final i in interviews)
        RecordRef(RecordType.interview, i.id): ReminderSubject(
          title: i.company,
          context: i.jobTitle,
          opens: RecordRef(RecordType.interview, i.id),
          isActive: i.status != InterviewStatus.rejected,
        ),
    };
  }

  AgendaItem _milestone(Milestone m, Opportunity o) => AgendaItem(
    ref: RecordRef(RecordType.milestone, m.id),
    opens: RecordRef(RecordType.opportunity, o.id),
    kind: AgendaKind.milestone,
    title: m.title,
    context: o.name,
    date: m.date,
    time: m.time,
    isDeadline: m.category.isDeadline,
    isAnnouncement: m.category.isAnnouncement,
    isDone: m.state == MilestoneState.completed,
    isCancelled:
        m.state == MilestoneState.cancelled ||
        (m.state == MilestoneState.pending && o.status.isAbandoned),
  );

  AgendaItem _round(InterviewRound r, Interview i) => AgendaItem(
    ref: RecordRef(RecordType.round, r.id),
    opens: RecordRef(RecordType.interview, i.id),
    kind: AgendaKind.interview,
    title: r.title,
    context: '${i.company} · ${i.jobTitle}',
    date: r.date,
    time: r.time,
    isDone: r.state == RoundState.completed,
    isCancelled:
        r.state == RoundState.cancelled ||
        (r.state == RoundState.scheduled &&
            i.status == InterviewStatus.rejected),
  );

  AgendaItem _followUp(Interview i) {
    final ref = RecordRef(RecordType.interview, i.id);
    return AgendaItem(
      ref: ref,
      opens: ref,
      kind: AgendaKind.interview,
      title: 'Follow up',
      context: '${i.company} · ${i.jobTitle}',
      date: i.followUpOn!,
      isCancelled: !i.status.isActive,
    );
  }

  AgendaItem _deadline(Deadline d) {
    final ref = RecordRef(RecordType.deadline, d.id);
    return AgendaItem(
      ref: ref,
      opens: ref,
      kind: AgendaKind.deadline,
      title: d.title,
      context: d.category.label,
      date: d.date,
      time: d.time,
      isDeadline: true,
      isDone: d.status == DeadlineStatus.completed,
      isCancelled: d.status == DeadlineStatus.cancelled,
    );
  }

  AgendaItem _event(Event e, LocalDate date) {
    final ref = RecordRef(RecordType.event, e.id);
    return AgendaItem(
      ref: ref,
      opens: ref,
      kind: AgendaKind.event,
      title: e.name,
      context: e.category.label,
      date: date,
      time: e.startTime,
      endTime: e.endTime,
      isRecurring: e.recurrence != Recurrence.none,
    );
  }
}

final agendaRepositoryProvider = Provider<AgendaRepository>(
  (ref) => DriftAgendaRepository(ref.watch(databaseProvider)),
);

final agendaProvider = StreamProvider.autoDispose
    .family<List<AgendaItem>, DateRange>(
      (ref, range) => ref.watch(agendaRepositoryProvider).watch(range),
    );

/// From a month ago, to catch what was missed, to a year ahead.
final dashboardAgendaProvider = StreamProvider.autoDispose<List<AgendaItem>>((
  ref,
) {
  final today = ref.watch(todayProvider);
  return ref.watch(agendaRepositoryProvider).watch((
    from: today.addDays(-30),
    to: today.addDays(366),
  ));
});
