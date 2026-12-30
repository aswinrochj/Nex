import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../errors/app_exception.dart';

/// The tables in a backup, parents before children. Scheduled notifications
/// are left out: they describe this phone and are rebuilt after a restore.
Map<String, TableInfo> backupTables(AppDatabase db) => {
  'opportunities': db.opportunities,
  'teamMembers': db.teamMembers,
  'milestones': db.milestones,
  'opportunityStatusHistory': db.opportunityStatusHistory,
  'interviews': db.interviews,
  'interviewRounds': db.interviewRounds,
  'interviewChecklistItems': db.interviewChecklistItems,
  'interviewStatusHistory': db.interviewStatusHistory,
  'events': db.events,
  'deadlines': db.deadlines,
  'notes': db.notes,
  'attachments': db.attachments,
  'reminders': db.reminders,
  'moneyEntries': db.moneyEntries,
  'monthlyBalances': db.monthlyBalances,
  'settings': db.settings,
};

typedef BackupRow = Map<String, Object?>;

/// The parsed content of a backup file.
class BackupData {
  const BackupData({
    required this.schemaVersion,
    required this.exportedAt,
    required this.tables,
    required this.hasAttachments,
  });

  static const _format = 'productivity-backup';

  /// Reads every record from [db] as stored, so nothing is lost in conversion.
  static Future<BackupData> read(
    AppDatabase db, {
    required DateTime now,
    bool withAttachments = true,
  }) => db.transaction(() async {
    final tables = <String, List<BackupRow>>{};
    for (final MapEntry(key: name, value: table) in backupTables(db).entries) {
      if (name == 'attachments' && !withAttachments) continue;
      final rows = await db
          .customSelect('SELECT * FROM ${table.actualTableName}')
          .get();
      tables[name] = [for (final row in rows) row.data];
    }
    return BackupData(
      schemaVersion: db.schemaVersion,
      exportedAt: now.toUtc(),
      tables: tables,
      hasAttachments: withAttachments,
    );
  });

  /// Throws [AppException] with an explanation if [text] is not a backup this
  /// version of the app can read.
  static BackupData parse(String text) {
    const damaged = AppException(
      'This backup file is damaged and cannot be read.',
    );
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw damaged;
    }
    if (json is! Map<String, dynamic> || json['format'] != _format) {
      throw const AppException('This file is not a backup from this app.');
    }
    final version = json['schemaVersion'];
    if (version is! int || version < 1) throw damaged;
    if (version > AppDatabase.currentVersion) {
      throw const AppException(
        'This backup was made by a newer version of the app. Update the app, '
        'then try again.',
      );
    }
    final exportedAt = DateTime.tryParse('${json['exportedAt']}');
    final hasAttachments = json['attachmentsIncluded'];
    if (exportedAt == null || hasAttachments is! bool) throw damaged;

    final tables = <String, List<BackupRow>>{};
    for (final name in _tableNames) {
      if (name == 'attachments' && !hasAttachments) continue;
      if (version < (_addedIn[name] ?? 0)) {
        tables[name] = const [];
        continue;
      }
      final rows = json[name];
      if (rows is! List) throw damaged;
      tables[name] = [
        for (final row in rows)
          if (row is Map<String, dynamic> &&
              row.values.every((v) => v == null || v is String || v is int))
            row
          else
            throw damaged,
      ];
    }
    return BackupData(
      schemaVersion: version,
      exportedAt: exportedAt,
      tables: tables,
      hasAttachments: hasAttachments,
    );
  }

  static const _tableNames = [
    'opportunities',
    'teamMembers',
    'milestones',
    'opportunityStatusHistory',
    'interviews',
    'interviewRounds',
    'interviewChecklistItems',
    'interviewStatusHistory',
    'events',
    'deadlines',
    'notes',
    'attachments',
    'reminders',
    'moneyEntries',
    'monthlyBalances',
    'settings',
  ];

  /// Tables that backups of earlier versions do not have.
  static const _addedIn = {'moneyEntries': 5, 'monthlyBalances': 5};

  final int schemaVersion;
  final DateTime exportedAt;
  final Map<String, List<BackupRow>> tables;

  /// False for a records-only export, which says nothing about attachments.
  final bool hasAttachments;

  int count(String table) => tables[table]?.length ?? 0;

  List<BackupRow> get attachments => tables['attachments'] ?? const [];

  BackupData withAttachmentRows(List<BackupRow> rows) => BackupData(
    schemaVersion: schemaVersion,
    exportedAt: exportedAt,
    tables: {...tables, 'attachments': rows},
    hasAttachments: true,
  );

  String encode(String appName) => jsonEncode({
    'format': _format,
    'app': appName,
    'schemaVersion': schemaVersion,
    'exportedAt': exportedAt.toIso8601String(),
    'attachmentsIncluded': hasAttachments,
    ...tables,
  });

  /// Replaces all records in [db] with these, or changes nothing.
  Future<void> restoreInto(
    AppDatabase db, {
    required Future<void> Function() verifySettings,
  }) async {
    try {
      await db.transaction(() async {
        final targets = backupTables(db);
        for (final table in targets.values.toList().reversed) {
          await db.delete(table).go();
        }
        for (final MapEntry(key: name, value: table) in targets.entries) {
          await _insertAll(db, table, tables[name] ?? const []);
          // Reading back converts every value, which rejects unknown statuses
          // and impossible dates before they are committed.
          await db.select(table).get();
        }
        await verifySettings();
      });
    } on AppException {
      rethrow;
    } on Object {
      throw const AppException(
        'This backup contains invalid records, so nothing was restored. Your '
        'current data was not changed.',
      );
    }
    db.markTablesUpdated(backupTables(db).values);
  }

  static Future<void> _insertAll(
    AppDatabase db,
    TableInfo table,
    List<BackupRow> rows,
  ) async {
    final columns = {for (final column in table.$columns) column.name};
    for (final row in rows) {
      // Only names from the schema reach the SQL text; values are bound.
      final names = row.keys.where(columns.contains).toList();
      await db.customInsert(
        'INSERT INTO ${table.actualTableName} (${names.join(', ')}) '
        'VALUES (${List.filled(names.length, '?').join(', ')})',
        variables: [for (final name in names) Variable(row[name])],
      );
    }
  }
}
