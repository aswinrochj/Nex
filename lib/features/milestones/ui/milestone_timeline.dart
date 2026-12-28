import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../data/milestone_repository.dart';
import '../domain/milestone_enums.dart';
import '../domain/milestone_status.dart';

/// An opportunity's milestones in date order. The checkbox marks one as done.
class MilestoneTimeline extends ConsumerWidget {
  const MilestoneTimeline({
    required this.opportunityId,
    required this.milestones,
    super.key,
  });

  final String opportunityId;
  final List<Milestone> milestones;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);

    return Card(
      child: Column(
        children: [
          for (final milestone in milestones) ...[
            _MilestoneTile(
              milestone: milestone,
              status: milestoneStatus(milestone.state, milestone.date, today),
            ),
            const Divider(),
          ],
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Add milestone'),
            onTap: () => context.push(Routes.newMilestone(opportunityId)),
          ),
        ],
      ),
    );
  }
}

class _MilestoneTile extends ConsumerWidget {
  const _MilestoneTile({required this.milestone, required this.status});

  final Milestone milestone;
  final MilestoneStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDone = status == MilestoneStatus.completed;
    return ListTile(
      leading: Checkbox(
        value: isDone,
        semanticLabel: '${milestone.title} completed',
        onChanged: status == MilestoneStatus.cancelled
            ? null
            : (_) => ref
                  .read(milestoneRepositoryProvider)
                  .setState(
                    milestone.id,
                    isDone ? MilestoneState.pending : MilestoneState.completed,
                  ),
      ),
      title: Text(milestone.title),
      subtitle: Text(formatDateTime(milestone.date, milestone.time)),
      trailing: Tag(
        status.label,
        tone: switch (status) {
          MilestoneStatus.upcoming => TagTone.accent,
          MilestoneStatus.completed => TagTone.positive,
          MilestoneStatus.dueToday || MilestoneStatus.missed => TagTone.warning,
          MilestoneStatus.cancelled => TagTone.neutral,
        },
      ),
      onTap: () => context.push(
        Routes.edit(RecordRef(RecordType.milestone, milestone.id)),
      ),
    );
  }
}
