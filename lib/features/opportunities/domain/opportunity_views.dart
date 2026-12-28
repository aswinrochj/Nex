import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../milestones/domain/milestone_enums.dart';
import 'opportunity_enums.dart';

/// An opportunity with the records shown alongside it.
class OpportunityDetails {
  const OpportunityDetails({
    required this.opportunity,
    required this.teamMembers,
    required this.milestones,
  });

  final Opportunity opportunity;
  final List<TeamMember> teamMembers;

  /// In date order.
  final List<Milestone> milestones;

  Milestone? get registrationDeadline => milestones
      .where((m) => m.category == MilestoneCategory.registrationDeadline)
      .firstOrNull;

  /// The next thing to happen, or null if nothing is pending.
  Milestone? nextMilestone(LocalDate today) => milestones
      .where((m) => m.state == MilestoneState.pending && m.date >= today)
      .firstOrNull;
}

enum OpportunitySort {
  nextDate('Next date'),
  dateAdded('Date added'),
  name('Name'),
  status('Status');

  const OpportunitySort(this.label);
  final String label;
}

class OpportunityFilter {
  const OpportunityFilter({
    this.query = '',
    this.category,
    this.status,
    this.sort = OpportunitySort.nextDate,
  });

  final String query;
  final OpportunityCategory? category;
  final OpportunityStatus? status;
  final OpportunitySort sort;

  bool get isNarrowed => query.isNotEmpty || category != null || status != null;

  OpportunityFilter copyWith({
    String? query,
    OpportunityCategory? Function()? category,
    OpportunityStatus? Function()? status,
    OpportunitySort? sort,
  }) => OpportunityFilter(
    query: query ?? this.query,
    category: category == null ? this.category : category(),
    status: status == null ? this.status : status(),
    sort: sort ?? this.sort,
  );

  List<OpportunityDetails> apply(
    List<OpportunityDetails> items,
    LocalDate today,
  ) {
    final needle = query.trim().toLowerCase();
    bool matches(OpportunityDetails item) {
      final o = item.opportunity;
      if (category != null && o.category != category) return false;
      if (status != null && o.status != status) return false;
      return needle.isEmpty ||
          [
            o.name,
            o.organizer,
            o.teamName,
            o.projectTitle,
            for (final m in item.teamMembers) m.name,
          ].any((text) => text?.toLowerCase().contains(needle) ?? false);
    }

    int byName(OpportunityDetails a, OpportunityDetails b) => a.opportunity.name
        .toLowerCase()
        .compareTo(b.opportunity.name.toLowerCase());

    int compare(OpportunityDetails a, OpportunityDetails b) => switch (sort) {
      OpportunitySort.name => 0,
      OpportunitySort.dateAdded => b.opportunity.createdAt.compareTo(
        a.opportunity.createdAt,
      ),
      OpportunitySort.status => a.opportunity.status.index.compareTo(
        b.opportunity.status.index,
      ),
      // Items with nothing ahead go last.
      OpportunitySort.nextDate => switch ((
        a.nextMilestone(today)?.date,
        b.nextMilestone(today)?.date,
      )) {
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
        (final x?, final y?) => x.compareTo(y),
      },
    };

    return items.where(matches).toList()..sort((a, b) {
      final order = compare(a, b);
      return order != 0 ? order : byName(a, b);
    });
  }
}
