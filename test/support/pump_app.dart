import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/app/app.dart';
import 'package:productivity_app/app/app_info.dart';
import 'package:productivity_app/core/backup/automatic_backup.dart';
import 'package:productivity_app/core/backup/backup_service.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/notifications/notification_gateway.dart';
import 'package:productivity_app/core/security/app_lock.dart';
import 'package:productivity_app/core/utilities/clock.dart';
import 'package:productivity_app/features/attachments/data/attachment_store.dart';
import 'package:productivity_app/features/cards/ui/card_screen.dart';
import 'package:productivity_app/features/money/ui/money_report_screen.dart';
import 'package:productivity_app/features/settings/data/settings_repository.dart';

import 'fixtures.dart';

const testAppInfo = AppInfo(
  name: 'Test App',
  version: '1.2.3',
  buildNumber: '4',
);

/// Writes nothing. File access does not complete in a widget test's fake time.
class _NoAutomaticBackup extends AutomaticBackup {
  @override
  BackupStatus build() => const BackupStatus();
  @override
  Future<void> run() async {}
  @override
  Future<void> refresh({String? error}) async {}
}

/// Pumps the whole app at a phone-sized window, on the database, clock and
/// fake notifications of [env].
Future<TestEnvironment> pumpApp(
  WidgetTester tester, {
  TestEnvironment? env,
  Size size = const Size(360, 740),
  double textScale = 1,
  CardSharer? shareCard,
  ReportSharer? shareReport,
  Authenticator? authenticator,
}) async {
  final environment = env ?? TestEnvironment();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appInfoProvider.overrideWithValue(testAppInfo),
        clockProvider.overrideWithValue(environment.clock),
        databaseProvider.overrideWithValue(environment.db),
        attachmentStoreProvider.overrideWithValue(environment.store),
        backupServiceProvider.overrideWithValue(environment.backup),
        notificationGatewayProvider.overrideWithValue(environment.gateway),
        appLockFileProvider.overrideWithValue(environment.lockFile),
        authenticatorProvider.overrideWithValue(
          authenticator ?? FakeAuthenticator(),
        ),
        if (shareCard != null) cardSharerProvider.overrideWithValue(shareCard),
        if (shareReport != null)
          reportSharerProvider.overrideWithValue(shareReport),
        automaticBackupProvider.overrideWith(_NoAutomaticBackup.new),
        initialSettingsProvider.overrideWithValue(
          await environment.settings.read(),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return environment;
}

/// Taps a primary navigation destination, in the bottom bar or the side rail.
Future<void> openTab(WidgetTester tester, String label) async {
  final navigation = find.byWidgetPredicate(
    (widget) => widget is NavigationBar || widget is NavigationRail,
  );
  await tapOn(
    tester,
    find.descendant(of: navigation, matching: find.text(label)),
  );
}

/// Looks for [finder] from the top of the screen's list to its end.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final list = find.descendant(
    of: find.byType(ListView).hitTestable().first,
    matching: find.byType(Scrollable),
  );
  tester.state<ScrollableState>(list.first).position.jumpTo(0);
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(finder, 120, scrollable: list.first);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) await scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapOn(tester, find.text(text));

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
  await tester.pumpAndSettle();
}

/// Picks [day] in the month the date picker opens at.
Future<void> pickDay(WidgetTester tester, String label, int day) async {
  await tapText(tester, label);
  await tester.tap(find.text('$day').last);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}
