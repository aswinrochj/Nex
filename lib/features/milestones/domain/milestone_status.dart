import '../../../core/domain/local_date.dart';
import 'milestone_enums.dart';

enum MilestoneStatus {
  upcoming('Upcoming'),
  dueToday('Due today'),
  completed('Completed'),
  missed('Missed'),
  cancelled('Cancelled');

  const MilestoneStatus(this.label);
  final String label;
}

/// Derived every time it is shown. A stored value would be wrong tomorrow.
MilestoneStatus milestoneStatus(
  MilestoneState state,
  LocalDate date,
  LocalDate today,
) => switch (state) {
  MilestoneState.completed => MilestoneStatus.completed,
  MilestoneState.cancelled => MilestoneStatus.cancelled,
  MilestoneState.pending when date < today => MilestoneStatus.missed,
  MilestoneState.pending when date == today => MilestoneStatus.dueToday,
  MilestoneState.pending => MilestoneStatus.upcoming,
};
