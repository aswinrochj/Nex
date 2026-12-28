import '../../../core/domain/local_date.dart';
import '../../events/domain/event_enums.dart';
import '../../interviews/domain/interview_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';

/// How far an opportunity got.
enum Stage { interested, registered, submitted, shortlisted, selected, winner }

/// The furthest stage reached, from an opportunity's statuses in the order
/// they were set.
///
/// Moving back to an earlier stage counts as correcting a mistake. An ending
/// such as "Rejected" keeps the stage reached before it.
Stage stageReached(Iterable<OpportunityStatus> history) {
  var stage = Stage.interested;
  for (final status in history) {
    stage = switch (status) {
      OpportunityStatus.interested => Stage.interested,
      OpportunityStatus.registered ||
      OpportunityStatus.inProgress => Stage.registered,
      OpportunityStatus.submitted => Stage.submitted,
      OpportunityStatus.shortlisted => Stage.shortlisted,
      OpportunityStatus.selected => Stage.selected,
      OpportunityStatus.winner => Stage.winner,
      // Being rejected means having applied, even if that was not recorded.
      OpportunityStatus.rejected =>
        stage.index < Stage.submitted.index ? Stage.submitted : stage,
      OpportunityStatus.completed =>
        stage.index < Stage.registered.index ? Stage.registered : stage,
      OpportunityStatus.withdrawn => stage,
    };
  }
  return stage;
}

/// A share of decided records. There is no percentage without any.
class Rate {
  const Rate(this.count, this.outOf);

  final int count;
  final int outOf;

  double? get value => outOf == 0 ? null : count / outOf;
}

typedef OpportunityFact = ({
  OpportunityCategory category,
  OpportunityStatus status,
  Stage stage,
  LocalDate startedOn,
});

typedef RoundFact = ({
  RoundKind kind,
  RoundState state,
  RoundOutcome outcome,
  LocalDate date,
});

class Analytics {
  Analytics({
    required this.opportunities,
    required this.interviewStatuses,
    required this.rounds,
    required this.upcoming,
    required this.completed,
  });

  final List<OpportunityFact> opportunities;
  final List<InterviewStatus> interviewStatuses;
  final List<RoundFact> rounds;

  /// Pending dated items from today on, and all completed ones.
  final int upcoming;
  final int completed;

  bool get isEmpty =>
      opportunities.isEmpty &&
      interviewStatuses.isEmpty &&
      upcoming == 0 &&
      completed == 0;

  int _reached(Stage stage) =>
      opportunities.where((o) => o.stage.index >= stage.index).length;
  int _withStatus(OpportunityStatus status) =>
      opportunities.where((o) => o.status == status).length;

  int get total => opportunities.length;
  int get registered => _reached(Stage.registered);
  int get submitted => _reached(Stage.submitted);
  int get shortlisted => _reached(Stage.shortlisted);
  int get selected => _reached(Stage.selected);
  int get winners => _reached(Stage.winner);
  int get rejected => _withStatus(OpportunityStatus.rejected);
  int get completedOpportunities => _withStatus(OpportunityStatus.completed);
  int get active => opportunities.where((o) => o.status.isActive).length;

  /// Shortlisted, out of those shortlisted or rejected.
  Rate get shortlistingRate =>
      _rate(Stage.shortlisted, {OpportunityStatus.rejected});

  /// Selected, out of those selected or rejected.
  Rate get selectionRate => _rate(Stage.selected, {OpportunityStatus.rejected});

  /// Won, out of those won, rejected or completed without a win.
  Rate get winningRate => _rate(Stage.winner, {
    OpportunityStatus.rejected,
    OpportunityStatus.completed,
  });

  /// Entries still waiting for a decision are in neither number.
  Rate _rate(Stage stage, Set<OpportunityStatus> misses) {
    final hits = _reached(stage);
    final missed = opportunities
        .where((o) => o.stage.index < stage.index && misses.contains(o.status))
        .length;
    return Rate(hits, hits + missed);
  }

  int get applications => interviewStatuses.length;
  int get interviewSelections =>
      interviewStatuses.where((s) => s == InterviewStatus.selected).length;
  int get interviewRejections =>
      interviewStatuses.where((s) => s == InterviewStatus.rejected).length;

  int _rounds(RoundKind kind, RoundState state) =>
      rounds.where((r) => r.kind == kind && r.state == state).length;

  /// Still to come. Attended ones are counted separately.
  int get interviewsScheduled =>
      _rounds(RoundKind.interview, RoundState.scheduled);
  int get interviewsAttended =>
      _rounds(RoundKind.interview, RoundState.completed);
  int get assessmentsCompleted =>
      _rounds(RoundKind.assessment, RoundState.completed);

  Map<OpportunityCategory, int> get byCategory => {
    for (final category in OpportunityCategory.values)
      if (opportunities.where((o) => o.category == category).length
          case final count when count > 0)
        category: count,
  };

  /// Opportunities that got at least as far as registering, by start month.
  List<int> participationIn(int year) => [
    for (var month = 1; month <= 12; month++)
      _participated
          .where((o) => o.startedOn.year == year && o.startedOn.month == month)
          .length,
  ];

  Map<int, int> get participationByYear {
    final counts = <int, int>{};
    for (final o in _participated) {
      counts.update(o.startedOn.year, (n) => n + 1, ifAbsent: () => 1);
    }
    return {for (final y in counts.keys.toList()..sort()) y: counts[y]!};
  }

  Iterable<OpportunityFact> get _participated =>
      opportunities.where((o) => o.stage != Stage.interested);

  /// Rounds passed and not passed in each month of [year].
  List<({int passed, int failed})> roundResultsIn(int year) => [
    for (var month = 1; month <= 12; month++)
      (
        passed: _results(year, month, RoundOutcome.passed),
        failed: _results(year, month, RoundOutcome.failed),
      ),
  ];

  int _results(int year, int month, RoundOutcome outcome) => rounds
      .where(
        (r) =>
            r.date.year == year &&
            r.date.month == month &&
            r.outcome == outcome,
      )
      .length;

  /// Years with anything to chart, newest first, always including [current].
  List<int> years(int current) => {
    current,
    for (final o in _participated) o.startedOn.year,
    for (final r in rounds)
      if (r.outcome != RoundOutcome.pending) r.date.year,
  }.toList()..sort((a, b) => b.compareTo(a));
}

/// Whether a past, non-recurring event counts as a completed activity.
bool eventIsOver(LocalDate date, Recurrence recurrence, LocalDate today) =>
    recurrence == Recurrence.none && date < today;
