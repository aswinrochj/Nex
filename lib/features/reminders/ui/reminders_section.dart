import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/section_header.dart';
import '../data/reminder_repository.dart';
import 'custom_reminder_dialog.dart';
import 'precise_timing_tile.dart';

/// Shows when a record will alert the user, and adds custom reminders to it.
/// Includes the reminders of its milestones or rounds.
class RemindersSection extends ConsumerWidget {
  const RemindersSection({required this.owner, this.offBecause, super.key});

  final RecordRef owner;

  /// Why the record is silent, for example "it is completed". Null if it isn't.
  final String? offBecause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(upcomingRemindersProvider);
    final reminders = [
      for (final item in all.value ?? const <PlannedNotification>[])
        if (item.payload == '$owner') item,
    ];
    final access = ref.watch(schedulerStatusProvider).access;
    final repository = ref.read(reminderRepositoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Reminders'),
        Card(
          child: Column(
            children: [
              if (reminders.isEmpty && all.hasValue) ...[
                ListTile(
                  leading: const Icon(Icons.notifications_off_outlined),
                  title: Text(
                    offBecause == null
                        ? 'No upcoming reminders'
                        : 'Reminders are off because $offBecause',
                  ),
                ),
                if (offBecause == null) const Divider(),
              ],
              if (access?.exactAlarms == false &&
                  reminders.any((item) => item.exact)) ...[
                const PreciseTimingTile(),
                const Divider(),
              ],
              for (final item in reminders) ...[
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(
                    formatDateTime(
                      LocalDate.of(item.fireAt),
                      LocalTime(item.fireAt.hour, item.fireAt.minute),
                    ),
                  ),
                  subtitle: Text(
                    item.spec.isCustom
                        ? item.spec.message ?? 'Custom reminder'
                        : '${item.title} · ${item.spec.label}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Delete reminder',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final delete = await confirm(
                        context,
                        title: 'Delete reminder?',
                        message: item.spec.label,
                        confirmLabel: 'Delete',
                        destructive: true,
                      );
                      if (delete) await repository.delete(item.key.reminderId);
                    },
                  ),
                ),
                const Divider(),
              ],
              if (offBecause == null)
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('Add custom reminder'),
                  onTap: () async {
                    final spec = await askForCustomReminder(context);
                    if (spec != null) await repository.add(owner, spec);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
