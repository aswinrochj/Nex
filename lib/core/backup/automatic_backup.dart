import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../utilities/clock.dart';
import 'backup_codec.dart';
import 'backup_service.dart';

@immutable
class BackupStatus {
  const BackupStatus({this.lastSuccess, this.lastExport, this.error});

  /// When the newest automatic copy was written.
  final DateTime? lastSuccess;
  final DateTime? lastExport;
  final String? error;
}

/// Writes an automatic copy shortly after changes, and daily while in use.
final automaticBackupProvider = NotifierProvider<AutomaticBackup, BackupStatus>(
  AutomaticBackup.new,
);

class AutomaticBackup extends Notifier<BackupStatus> {
  static const debounce = Duration(seconds: 10);
  static const maxAge = Duration(hours: 24);

  Timer? _timer;
  Future<void> _queue = Future.value();

  @override
  BackupStatus build() {
    final db = ref.watch(databaseProvider);
    final changes = db
        .tableUpdates(TableUpdateQuery.onAllTables(backupTables(db).values))
        .listen((_) {
          _timer?.cancel();
          _timer = Timer(debounce, run);
        });
    final lifecycle = AppLifecycleListener(
      onResume: _runIfOld,
      // Android may end the app in the background, so do not wait any longer.
      onPause: () {
        if (_timer?.isActive ?? false) unawaited(run());
      },
    );
    ref.onDispose(() {
      _timer?.cancel();
      unawaited(changes.cancel());
      lifecycle.dispose();
    });
    unawaited(Future.microtask(_runIfOld));
    return const BackupStatus();
  }

  Future<void> _runIfOld() async {
    await refresh();
    if (!ref.mounted) return;
    final last = state.lastSuccess;
    final now = ref.read(clockProvider)();
    if (last == null || now.difference(last) > maxAge) await run();
  }

  Future<void> run() {
    _timer?.cancel();
    return _queue = _queue.then((_) async {
      if (!ref.mounted) return;
      String? error;
      try {
        await ref.read(backupServiceProvider).writeAutomaticCopy();
      } on Object {
        error =
            'The last automatic backup failed. Check that the phone has free '
            'space.';
      }
      await refresh(error: error);
    });
  }

  /// Reads the status from the files themselves, so it cannot be wrong.
  Future<void> refresh({String? error}) async {
    if (!ref.mounted) return;
    final service = ref.read(backupServiceProvider);
    final copies = await service.automaticCopies();
    final next = BackupStatus(
      lastSuccess: copies.isEmpty ? null : await copies.first.lastModified(),
      lastExport: await service.lastExport(),
      error: error,
    );
    if (ref.mounted) state = next;
  }
}
