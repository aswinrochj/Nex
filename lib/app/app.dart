import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/backup/automatic_backup.dart';
import '../core/notifications/notification_scheduler.dart';
import '../core/security/app_lock_gate.dart';
import '../features/settings/data/settings_repository.dart';
import 'app_info.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Started here so that they run for as long as the app does.
    ref
      ..listen(schedulerStatusProvider, (_, _) {})
      ..listen(automaticBackupProvider, (_, _) {});

    return MaterialApp.router(
      title: ref.watch(appInfoProvider).name,
      // The banner would cover the app bar actions in debug builds.
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppLockGate(child: child!),
    );
  }
}
