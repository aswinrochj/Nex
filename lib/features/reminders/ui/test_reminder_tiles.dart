import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/widgets/form_scaffold.dart';

/// Lets the user check that alerts reach them, at once or as a real alarm.
class TestReminderTiles extends ConsumerWidget {
  const TestReminderTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gateway = ref.read(notificationGatewayProvider);

    Future<void> send(Future<void> Function() test, {String? sent}) async {
      if (ref.read(schedulerStatusProvider).access?.notifications == false) {
        showMessage(context, 'Allow notifications first.');
        return;
      }
      String? message = sent;
      try {
        await test();
      } on Object {
        message = 'The notification could not be sent.';
      }
      if (message != null && context.mounted) showMessage(context, message);
    }

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.send_outlined),
          title: const Text('Send a test notification'),
          onTap: () => send(gateway.showTest),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('Test a reminder in 1 minute'),
          subtitle: const Text(
            'Close the app and wait. It arrives the same way as your '
            'reminders.',
          ),
          onTap: () => send(
            gateway.scheduleTest,
            sent: ref.read(schedulerStatusProvider).access?.exactAlarms == false
                ? 'Close the app now. With precise timing off, the test can '
                      'take several minutes.'
                : 'Close the app now. The test arrives in about a minute.',
          ),
        ),
      ],
    );
  }
}
