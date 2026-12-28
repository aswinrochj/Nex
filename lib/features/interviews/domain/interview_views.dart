import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import 'interview_enums.dart';

class InterviewDetails {
  const InterviewDetails({
    required this.interview,
    required this.rounds,
    required this.checklist,
  });

  final Interview interview;

  /// In date order.
  final List<InterviewRound> rounds;
  final List<ChecklistItem> checklist;

  InterviewRound? nextRound(LocalDate today) => rounds
      .where((r) => r.state == RoundState.scheduled && r.date >= today)
      .firstOrNull;
}
