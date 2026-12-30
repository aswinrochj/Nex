import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_body.dart';
import '../../reminders/ui/precise_timing_tile.dart';
import '../data/event_repository.dart';
import '../domain/recurrence_text.dart';
import '../domain/repeating_alert.dart';
import 'events_screen.dart';

/// Everything that repeats daily or weekly, with the next one on top.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(currentTimeProvider);
    final access = ref.watch(schedulerStatusProvider).access;
    void add() => context.push(Routes.newAlert);

    return Scaffold(
      appBar: AppBar(title: const Text('Daily and weekly alerts')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Add alert'),
        onPressed: add,
      ),
      body: AsyncValueView(
        value: ref.watch(eventsProvider),
        onRetry: () => ref.invalidate(eventsProvider),
        builder: (events) {
          final alerts = <({Event event, LocalDate next})>[
            for (final event in events)
              if (event.isDailyOrWeekly)
                if (event.nextAfter(now) case final next?)
                  (event: event, next: next),
          ]..sort((a, b) => _start(a).compareTo(_start(b)));
          if (alerts.isEmpty) {
            return const EmptyState(
              icon: Icons.event_repeat,
              title: 'No alerts yet',
              message:
                  'Add a contest that takes place every Wednesday or Saturday, '
                  'or something you do every day. You will be reminded each '
                  'time.',
            );
          }
          return PageBody(
            children: [
              if (access?.exactAlarms == false)
                const Padding(
                  padding: EdgeInsets.only(bottom: Insets.sm),
                  child: Card(child: PreciseTimingTile()),
                ),
              for (final alert in alerts)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.sm),
                  child: _AlertCard(
                    event: alert.event,
                    next: alert.next,
                    today: LocalDate.of(now),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static DateTime _start(({Event event, LocalDate next}) alert) =>
      alert.next.at(alert.event.startTime);
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.event,
    required this.next,
    required this.today,
  });

  final Event event;
  final LocalDate next;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final time = event.startTime;
    return Card(
      child: ListTile(
        leading: Icon(iconOf(event.category)),
        title: Text(event.name),
        subtitle: Text(
          [
            describeRecurrence(event),
            if (time != null) 'at ${formatTime(time)}',
          ].join(' '),
        ),
        trailing: Text(formatRelative(next, today)),
        onTap: () =>
            context.push(Routes.record(RecordRef(RecordType.event, event.id))),
      ),
    );
  }
}
