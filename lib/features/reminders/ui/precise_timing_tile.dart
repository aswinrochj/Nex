import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/widgets/form_scaffold.dart';

/// Warns that reminders set for a precise time may be late, and offers the
/// permission that prevents it. Android leaves it off for new apps.
class PreciseTimingTile extends ConsumerWidget {
  const PreciseTimingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: const Icon(Icons.alarm),
      title: const Text('Precise timing is off'),
      subtitle: const Text(
        'Reminders may arrive late. Tap to allow alarms for this app.',
      ),
      onTap: () async {
        try {
          await ref.read(notificationGatewayProvider).requestExactAlarms();
        } on Object {
          if (context.mounted) {
            showMessage(context, 'The system settings could not be opened.');
          }
        }
        await ref.read(schedulerStatusProvider.notifier).sync();
      },
    );
  }
}
