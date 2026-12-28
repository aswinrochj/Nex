import 'package:drift/drift.dart' show TableOrViewStatements;
import 'package:flutter/material.dart' show AlertDialog;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:productivity_app/app/app.dart';
import 'package:productivity_app/core/backup/backup_codec.dart';
import 'package:productivity_app/core/backup/backup_service.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/core/notifications/notification_gateway.dart';
import 'package:productivity_app/core/notifications/notification_scheduler.dart';
import 'package:productivity_app/features/attachments/data/attachment_repository.dart';
import 'package:productivity_app/main.dart';

import '../test/support/pump_app.dart';

/// Runs on a device or emulator with the real database, files and
/// notification plugin. It erases the app's data, so never run it on a phone
/// that holds records you need. It passes in airplane mode.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('create, remind, edit, back up, erase, restore, delete', (
    tester,
  ) async {
    final container = await bootstrap();
    addTearDown(container.dispose);
    final db = container.read(databaseProvider);
    final backup = container.read(backupServiceProvider);
    await backup.eraseEverything();

    Future<Set<int>> pending() async {
      await container.read(notificationSchedulerProvider).sync();
      return container.read(notificationGatewayProvider).pendingIds();
    }

    Future<Map<String, List<BackupRow>>> records() async =>
        (await BackupData.read(db, now: DateTime.now())).tables;

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.pumpAndSettle();
    expect(await pending(), isEmpty);

    // Create an opportunity.
    await tapText(tester, 'Add Hackathon');
    await enter(tester, 'Name', 'Smart India Hackathon');
    await tapText(tester, 'Save');
    await openTab(tester, 'Opportunities');
    await tapText(tester, 'Smart India Hackathon');

    // Add milestones. Each gets the default reminders.
    for (final title in ['Round 1', 'Finals']) {
      await tapText(tester, 'Add milestone');
      await enter(tester, 'Title', title);
      await tapText(tester, 'Date');
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').last);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Save');
    }
    final afterCreating = await pending();
    expect(afterCreating, isNotEmpty);

    // Configure reminders on one of them.
    final before = await db.reminders.count().getSingle();
    await tapText(tester, 'Finals');
    await tapText(tester, 'Add reminder');
    await tapText(tester, '1 week before');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await enter(tester, 'Title', 'Grand finale');
    await tapText(tester, 'Save');
    expect(await db.reminders.count().getSingle(), before + 1);
    expect(find.text('Grand finale'), findsOneWidget);
    final afterEditing = await pending();
    expect(afterEditing, hasLength(afterCreating.length + 1));

    // Add a custom reminder to the opportunity itself.
    await tapText(tester, 'Add custom reminder');
    await enter(tester, 'Message (optional)', 'Form the team');
    Finder inDialog(String label) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(label),
    );
    await tester.tap(inDialog('Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Add');
    final withCustom = await pending();
    expect(withCustom, hasLength(afterEditing.length + 1));

    // Attach a file, export, and erase.
    final id = (await db.select(db.opportunities).get()).single.id;
    final owner = RecordRef(RecordType.opportunity, id);
    final attachments = container.read(attachmentRepositoryProvider);
    await attachments.add(owner, 'idea.txt', Stream.value([1, 2, 3]));
    final saved = await records();
    final export = await backup.exportArchive(password: 'correct horse');
    await backup.eraseEverything();
    await tester.pumpAndSettle();
    expect((await records()).values.every((rows) => rows.isEmpty), isTrue);
    expect(await pending(), isEmpty, reason: 'erased records stay silent');

    // Restore.
    await backup.restore(
      await backup.inspect(export.file.path, password: 'correct horse'),
    );
    await tester.pumpAndSettle();
    expect(await records(), saved);
    final attachment = (await attachments.watch(owner).first).single;
    expect(await attachments.read(attachment), [1, 2, 3]);
    expect(await pending(), hasLength(withCustom.length));

    // Delete.
    await goBack(tester);
    await tapText(tester, 'Smart India Hackathon');
    await tapOn(tester, find.byTooltip('Show menu'));
    await tapText(tester, 'Delete');
    await tapText(tester, 'Delete');
    expect(await db.milestones.count().getSingle(), 0);
    expect(await db.reminders.count().getSingle(), 0);
    expect(await pending(), isEmpty);
  });
}
