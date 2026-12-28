import 'package:flutter/material.dart';

import '../../../core/widgets/page_body.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  // Each statement must stay true of the release build. The tests in
  // test/android_config_test.dart and test/core/ guard them.
  static const _statements = [
    (
      icon: Icons.wifi_off,
      title: 'Works offline',
      body: 'The app does not have permission to use the internet.',
    ),
    (
      icon: Icons.enhanced_encryption_outlined,
      title: 'Encrypted on this phone',
      body:
          'Records, attachments and automatic backups are encrypted. The key '
          'is protected by Android\'s Keystore and cannot leave this phone.',
    ),
    (
      icon: Icons.password,
      title: 'Backups with your password',
      body:
          'Complete backups can only be opened with the password you choose. '
          'It is not stored anywhere, so it cannot be recovered. "Export '
          'records only" is the exception: that file is readable.',
    ),
    (
      icon: Icons.cloud_off_outlined,
      title: 'No cloud copies',
      body:
          'Your records are left out of Android cloud backup and of transfers '
          'to a new phone. Use an exported backup to move them.',
    ),
    (
      icon: Icons.person_off_outlined,
      title: 'No account or tracking',
      body: 'There is no sign-in, advertising or usage tracking.',
    ),
    (
      icon: Icons.notifications_none,
      title: 'What is not encrypted',
      body:
          'Android needs the text of upcoming reminders to show them, so it '
          'is kept in the app\'s private storage without encryption. Turn on '
          '"Hide details in notifications" to leave out names and dates. '
          'What you share, or open in another app, is up to that app.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy and security')),
      body: PageBody(
        children: [
          Card(
            child: Column(
              children: [
                for (final (index, item) in _statements.indexed) ...[
                  if (index > 0) const Divider(),
                  ListTile(
                    leading: Icon(item.icon),
                    title: Text(item.title),
                    subtitle: Text(item.body),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
