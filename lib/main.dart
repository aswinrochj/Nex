import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/app_info.dart';
import 'app/licences.dart';
import 'app/recovery_app.dart';
import 'app/router.dart';
import 'core/backup/backup_service.dart';
import 'core/database/app_database.dart';
import 'core/database/database_encryption.dart';
import 'core/domain/record_ref.dart';
import 'core/notifications/android_notification_gateway.dart';
import 'core/notifications/notification_gateway.dart';
import 'core/notifications/notification_scheduler.dart';
import 'core/security/app_lock.dart';
import 'core/security/key_vault.dart';
import 'core/security/storage_keys.dart';
import 'features/agenda/data/agenda_repository.dart';
import 'features/attachments/data/attachment_repository.dart';
import 'features/attachments/data/attachment_store.dart';
import 'features/settings/data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  addLicences();
  await _start();
}

Future<void> _start() async {
  try {
    final container = await bootstrap();
    runApp(UncontrolledProviderScope(container: container, child: const App()));
  } on Object catch (error) {
    runApp(
      RecoveryApp(
        isLocked: error is StorageLocked,
        onRetry: _start,
        onStartOver: () async {
          await _deleteLockedData();
          await _start();
        },
      ),
    );
  }
}

/// For data whose key is lost. Backups that the user exported are elsewhere.
Future<void> _deleteLockedData() async {
  final support = await getApplicationSupportDirectory();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final file = File('${_databaseIn(support).path}$suffix');
    if (file.existsSync()) await file.delete();
  }
  for (final folder in [_attachmentsIn(support), _backupsIn(support)]) {
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
  await const AndroidKeyVault().forget();
}

File _databaseIn(Directory support) =>
    File(p.join(support.path, AppDatabase.fileName));
Directory _attachmentsIn(Directory support) =>
    Directory(p.join(support.path, 'attachments'));
Directory _backupsIn(Directory support) =>
    Directory(p.join(support.path, 'backups'));

/// Prepares everything the first frame needs.
Future<ProviderContainer> bootstrap() async {
  final package = await PackageInfo.fromPlatform();
  final support = await getApplicationSupportDirectory();
  final keys = await unlockStorage(
    const AndroidKeyVault(),
    _databaseIn(support),
  );
  final database = AppDatabase.onDevice(keys.database);
  final gateway = AndroidNotificationGateway();

  final container = ProviderContainer(
    overrides: [
      appInfoProvider.overrideWithValue(
        AppInfo(
          name: package.appName,
          version: package.version,
          buildNumber: package.buildNumber,
        ),
      ),
      databaseProvider.overrideWithValue(database),
      attachmentStoreProvider.overrideWithValue(
        AttachmentStore(_attachmentsIn(support), keys.files),
      ),
      storageSealerProvider.overrideWithValue(keys.files),
      appLockFileProvider.overrideWithValue(
        AppLockFile(File(p.join(support.path, 'app-lock'))),
      ),
      backupLocationsProvider.overrideWithValue((
        automatic: _backupsIn(support),
        temporary: await getTemporaryDirectory(),
      )),
      notificationGatewayProvider.overrideWithValue(gateway),
      initialSettingsProvider.overrideWithValue(
        await DriftSettingsRepository(database).read(),
      ),
    ],
  );

  void open(String? payload) {
    final ref = RecordRef.tryParse(payload);
    if (ref == null) return;
    unawaited(container.read(routerProvider).push(Routes.record(ref)));
  }

  await gateway.initialize(onOpen: open);
  final launchedBy = await gateway.launchPayload();
  if (launchedBy != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => open(launchedBy));
  }
  unawaited(_tidyUp(container));
  return container;
}

/// Housekeeping that the first frame does not have to wait for.
Future<void> _tidyUp(ProviderContainer container) async {
  final backup = container.read(backupServiceProvider);
  final store = container.read(attachmentStoreProvider);
  await backup.clearTemporary();
  await container.read(attachmentRepositoryProvider).cleanUp();
  await store.sealLegacyFiles();
  await backup.sealLegacyCopies();
}

/// Started by TimeChangeReceiver.kt when the time zone or clock changes.
@pragma('vm:entry-point')
Future<void> rescheduleInBackground() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  AppDatabase? database;
  try {
    final support = await getApplicationSupportDirectory();
    final master = await const AndroidKeyVault().read();
    // Until the first start after an update, the records are not encrypted.
    // Encrypting them can take longer than Android allows here.
    if (master == null ||
        databaseStateOf(_databaseIn(support)) != DatabaseState.encrypted) {
      return;
    }
    final keys = await StorageKeys.from(master);
    database = AppDatabase.onDevice(keys.database);
    final gateway = AndroidNotificationGateway();
    await gateway.initialize();
    await NotificationScheduler(
      database: database,
      agenda: DriftAgendaRepository(database),
      settings: DriftSettingsRepository(database),
      gateway: gateway,
      now: DateTime.now,
    ).sync(force: true);
  } finally {
    await database?.close();
    await const MethodChannel('app.productivity/background')
        .invokeMethod<void>('done');
  }
}
