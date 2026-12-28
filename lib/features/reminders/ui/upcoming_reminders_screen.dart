import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import 'precise_timing_tile.dart';
import 'test_reminder_tiles.dart';

/// Every alert that is on its way, in the order they arrive.
class UpcomingRemindersScreen extends ConsumerWidget {
  const UpcomingRemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(schedulerStatusProvider).access;
    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming reminders')),
      body: AsyncValueView(
        value: ref.watch(upcomingRemindersProvider),
        onRetry: () => ref.invalidate(upcomingRemindersProvider),
        builder: (reminders) => ListView.builder(
          padding: const EdgeInsets.all(Insets.md),
          itemCount: reminders.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _Header(
                blocked: access?.notifications == false,
                late: access?.exactAlarms == false,
                isEmpty: reminders.isEmpty,
              );
            }
            final item = reminders[index - 1];
            final date = LocalDate.of(item.fireAt);
            final startsDay =
                index == 1 || LocalDate.of(reminders[index - 2].fireAt) != date;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (startsDay) SectionHeader(formatLongDate(date)),
                _ReminderTile(item),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.blocked,
    required this.late,
    required this.isEmpty,
  });

  final bool blocked;
  final bool late;
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocked)
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_off_outlined),
              title: const Text('Notifications are off'),
              subtitle: const Text('Allow them in Settings to get reminders.'),
              onTap: () => context.push(Routes.settings),
            ),
          ),
        if (late) const Card(child: PreciseTimingTile()),
        const Card(child: TestReminderTiles()),
        if (isEmpty)
          const EmptyState(
            icon: Icons.notifications_none,
            title: 'No upcoming reminders',
            message:
                'Add a date to an opportunity, or a custom reminder to '
                'anything, and it will be listed here.',
          ),
      ],
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile(this.item);

  final PlannedNotification item;

  @override
  Widget build(BuildContext context) {
    final opens = RecordRef.tryParse(item.payload);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.notifications_active_outlined),
        title: Text(item.title),
        subtitle: Text(
          '${formatTime(LocalTime(item.fireAt.hour, item.fireAt.minute))}\n'
          '${item.body}',
        ),
        onTap: opens == null ? null : () => context.push(Routes.record(opens)),
      ),
    );
  }
}
