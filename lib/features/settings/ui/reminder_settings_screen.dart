import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../data/settings_repository.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Default reminders')),
      body: PageBody(
        children: [
          const Text(
            'New entries start with these reminders. Entries you already have '
            'stay as they are.',
          ),
          for (final group in ReminderGroup.values) ...[
            SectionHeader(group.label),
            ReminderField(
              value: settings.remindersFor(group),
              kinds: const [
                ReminderKind.daysBefore,
                ReminderKind.minutesBefore,
              ],
              onChanged: (specs) => ref
                  .read(settingsRepositoryProvider)
                  .setReminderDefaults(group, specs),
            ),
          ],
        ],
      ),
    );
  }
}
