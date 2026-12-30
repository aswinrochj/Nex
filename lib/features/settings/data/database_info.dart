import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';

typedef DatabaseInfo = ({
  int records,
  int attachments,
  int attachmentBytes,
  int schemaVersion,
});

final databaseInfoProvider = StreamProvider.autoDispose<DatabaseInfo>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchTables(
    [
      db.opportunities,
      db.interviews,
      db.events,
      db.deadlines,
      db.moneyEntries,
      db.attachments,
    ],
    () async {
      final row = await db
          .customSelect(
            'SELECT (SELECT COUNT(*) FROM opportunities) + '
            '(SELECT COUNT(*) FROM interviews) + '
            '(SELECT COUNT(*) FROM events) + '
            '(SELECT COUNT(*) FROM deadlines) + '
            '(SELECT COUNT(*) FROM money_entries) AS records, '
            '(SELECT COUNT(*) FROM attachments) AS attachments, '
            '(SELECT COALESCE(SUM(size_bytes), 0) FROM attachments) AS bytes',
          )
          .getSingle();
      return (
        records: row.read<int>('records'),
        attachments: row.read<int>('attachments'),
        attachmentBytes: row.read<int>('bytes'),
        schemaVersion: db.schemaVersion,
      );
    },
  );
});
