import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_info.dart';
import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/backup/automatic_backup.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../reminders/ui/test_reminder_tiles.dart';
import '../data/database_info.dart';
import '../data/settings_repository.dart';
import 'app_lock_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _erase(BuildContext context, WidgetRef ref) async {
    final proceed = await confirm(
      context,
      title: 'Delete all data?',
      message:
          'Every record, note, attachment, setting and automatic backup in '
          'the app will be deleted. Backups you exported are not affected.',
      confirmLabel: 'Continue',
      destructive: true,
    );
    if (!proceed || !context.mounted) return;
    final certain = await confirm(
      context,
      title: 'Are you sure?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete everything',
      destructive: true,
    );
    if (!certain) return;
    String message;
    try {
      await ref.read(backupServiceProvider).eraseEverything();
      message = 'All data was deleted.';
    } on Object {
      message = 'Some data could not be deleted. Try again.';
    }
    if (context.mounted) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(appInfoProvider);
    final settings = ref.watch(settingsProvider);
    final repository = ref.read(settingsRepositoryProvider);
    final backup = ref.watch(automaticBackupProvider);
    final records = ref.watch(databaseInfoProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageBody(
        children: [
          const SectionHeader('Profile'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Your name'),
              subtitle: Text(
                settings.userName ?? 'Add it to see it on the home screen',
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final name = await askForText(
                  context,
                  title: 'Your name',
                  initial: settings.userName ?? '',
                  allowEmpty: true,
                  maxLength: 30,
                );
                if (name != null) await repository.setUserName(name);
              },
            ),
          ),
          const SectionHeader('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (selection) =>
                    repository.setThemeMode(selection.single),
              ),
            ),
          ),
          const SectionHeader('Notifications'),
          const _NotificationCard(),
          const SectionHeader('Security'),
          Card(
            child: Column(
              children: [
                const AppLockTile(),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Privacy and security'),
                  subtitle: const Text('How your data is protected'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.privacy),
                ),
              ],
            ),
          ),
          const SectionHeader('Backup'),
          Card(
            child: ListTile(
              leading: Icon(
                backup.error == null
                    ? Icons.backup_outlined
                    : Icons.error_outline,
              ),
              title: const Text('Backup and restore'),
              subtitle: Text(
                backup.error ??
                    (backup.lastExport == null
                        ? 'You have not exported a backup yet'
                        : 'Last export: '
                              '${formatTimestamp(backup.lastExport!)}'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.backup),
            ),
          ),
          const SectionHeader('Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storage_outlined),
                  title: const Text('Database'),
                  subtitle: Text(
                    records == null
                        ? 'Loading…'
                        : '${plural(records.records, 'record')}, '
                              '${plural(records.attachments, 'attachment')} '
                              '(${formatBytes(records.attachmentBytes)}), '
                              'version ${records.schemaVersion}',
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: const Text('Delete all data'),
                  onTap: () => _erase(context, ref),
                ),
              ],
            ),
          ),
          const SectionHeader('About'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(info.name),
                  subtitle: Text('Version ${info.versionLabel}'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Open-source licences'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: info.name,
                    applicationVersion: info.versionLabel,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  const _NotificationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(schedulerStatusProvider);
    final gateway = ref.read(notificationGatewayProvider);
    final settings = ref.watch(settingsProvider);
    final access = status.access;

    Future<void> ask(Future<void> Function() request) async {
      try {
        await request();
      } on Object {
        if (context.mounted) {
          showMessage(context, 'The system settings could not be opened.');
        }
      }
      await ref.read(schedulerStatusProvider.notifier).sync();
    }

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              access?.notifications ?? true
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            title: const Text('Notifications'),
            subtitle: Text(switch (access?.notifications) {
              null => 'Checking…',
              true => 'Allowed',
              false => 'Off. Reminders cannot be shown.',
            }),
            trailing: access?.notifications == false
                ? FilledButton(
                    onPressed: () => ask(gateway.requestNotifications),
                    child: const Text('Allow'),
                  )
                : null,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.alarm),
            title: const Text('Precise timing'),
            subtitle: Text(
              access?.exactAlarms ?? false
                  ? 'Allowed. Reminders set for minutes or hours before arrive '
                        'on time.'
                  : 'Off. Android may deliver reminders late. Allow alarms if '
                        'you rely on "1 hour before" reminders.',
            ),
            trailing: access?.exactAlarms == false
                ? OutlinedButton(
                    onPressed: () => ask(gateway.requestExactAlarms),
                    child: const Text('Allow'),
                  )
                : null,
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              status.error == null
                  ? Icons.event_available
                  : Icons.error_outline,
            ),
            title: Text('${plural(status.scheduled, 'reminder')} scheduled'),
            subtitle: Text(
              status.error ??
                  (status.waiting > 0
                      ? '${status.waiting} later ones are added when you open '
                            'the app closer to the date.'
                      : 'Some phones delay or block reminders to save battery. '
                            'If one is missing, turn off battery optimisation '
                            'for this app.'),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.notifications_none),
            title: const Text('Upcoming reminders'),
            subtitle: const Text('Every alert and when it arrives'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.upcomingReminders),
          ),
          const Divider(),
          const TestReminderTiles(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.tune),
            title: const Text('Default reminders'),
            subtitle: const Text('What new entries start with'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(Routes.reminderSettings),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.visibility_off_outlined),
            title: const Text('Hide details in notifications'),
            subtitle: const Text('Show only that there is a reminder'),
            value: settings.hideNotificationDetails,
            onChanged: (hide) => ref
                .read(settingsRepositoryProvider)
                .setHideNotificationDetails(hide: hide),
          ),
        ],
      ),
    );
  }
}
