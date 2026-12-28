import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';

class SearchHit {
  const SearchHit({
    required this.opens,
    required this.title,
    required this.detail,
  });

  final RecordRef opens;
  final String title;

  /// Where the text was found, such as "Note" or "Team member: Asha".
  final String detail;
}

abstract interface class SearchRepository {
  /// Case-insensitive. Each record appears once, best match first.
  Future<List<SearchHit>> search(String query);
}

class DriftSearchRepository implements SearchRepository {
  DriftSearchRepository(this._db);

  final AppDatabase _db;

  // One row per searchable text: the record to open, its title, the text to
  // match, and how to describe the match. Lower rank sorts first.
  static const _sql = '''
WITH texts(type, id, title, body, detail, rank) AS (
  SELECT 'opportunity', id, name, name, 'Opportunity', 0 FROM opportunities
  UNION ALL SELECT 'opportunity', id, name, organizer, 'Organizer: ' || organizer, 1 FROM opportunities
  UNION ALL SELECT 'opportunity', id, name, team_name, 'Team: ' || team_name, 1 FROM opportunities
  UNION ALL SELECT 'opportunity', id, name, project_title, 'Project: ' || project_title, 1 FROM opportunities
  UNION ALL SELECT 'opportunity', id, name, description, 'Description', 2 FROM opportunities
  UNION ALL SELECT 'opportunity', o.id, o.name, t.name, 'Team member: ' || t.name, 1
    FROM team_members t JOIN opportunities o ON o.id = t.opportunity_id
  UNION ALL SELECT 'opportunity', o.id, o.name, m.title, 'Milestone: ' || m.title, 1
    FROM milestones m JOIN opportunities o ON o.id = m.opportunity_id
  UNION ALL SELECT 'opportunity', o.id, o.name, n.body, 'Note', 2
    FROM notes n LEFT JOIN milestones m ON m.id = n.milestone_id
    JOIN opportunities o ON o.id = COALESCE(n.opportunity_id, m.opportunity_id)
  UNION ALL SELECT 'interview', id, company, company, job_title, 0 FROM interviews
  UNION ALL SELECT 'interview', id, company, job_title, job_title, 0 FROM interviews
  UNION ALL SELECT 'interview', id, company, recruiter_contact, 'Recruiter: ' || recruiter_contact, 1 FROM interviews
  UNION ALL SELECT 'interview', id, company, preparation_notes, 'Preparation notes', 2 FROM interviews
  UNION ALL SELECT 'interview', i.id, i.company, r.title, 'Round: ' || r.title, 1
    FROM interview_rounds r JOIN interviews i ON i.id = r.interview_id
  UNION ALL SELECT 'interview', i.id, i.company, n.body, 'Note', 2
    FROM notes n LEFT JOIN interview_rounds r ON r.id = n.round_id
    JOIN interviews i ON i.id = COALESCE(n.interview_id, r.interview_id)
  UNION ALL SELECT 'event', id, name, name, 'Event', 0 FROM events
  UNION ALL SELECT 'event', id, name, person_or_organizer, person_or_organizer, 1 FROM events
  UNION ALL SELECT 'event', id, name, location, 'Location: ' || location, 1 FROM events
  UNION ALL SELECT 'event', id, name, description, 'Description', 2 FROM events
  UNION ALL SELECT 'event', e.id, e.name, n.body, 'Note', 2 FROM notes n JOIN events e ON e.id = n.event_id
  UNION ALL SELECT 'deadline', id, title, title, 'Deadline', 0 FROM deadlines
  UNION ALL SELECT 'deadline', id, title, description, 'Description', 2 FROM deadlines
  UNION ALL SELECT 'deadline', d.id, d.title, n.body, 'Note', 2 FROM notes n JOIN deadlines d ON d.id = n.deadline_id
)
SELECT type, id, title, detail FROM texts
WHERE body LIKE ?1 ESCAPE '!' ORDER BY rank, title COLLATE NOCASE, id
''';

  @override
  Future<List<SearchHit>> search(String query) async {
    final text = query.trim();
    if (text.isEmpty) return const [];
    // % and _ are wildcards in LIKE; escape them so they match themselves.
    final escaped = text.replaceAllMapped(RegExp('[!%_]'), (m) => '!${m[0]}');
    final rows = await _db
        .customSelect(_sql, variables: [Variable('%$escaped%')])
        .get();

    final hits = <RecordRef, SearchHit>{};
    for (final row in rows) {
      final ref = RecordRef(
        RecordType.values.byName(row.read('type')),
        row.read('id'),
      );
      hits.putIfAbsent(
        ref,
        () => SearchHit(
          opens: ref,
          title: row.read('title'),
          detail: row.read('detail'),
        ),
      );
    }
    return hits.values.toList();
  }
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => DriftSearchRepository(ref.watch(databaseProvider)),
);

final searchProvider = FutureProvider.autoDispose
    .family<List<SearchHit>, String>(
      (ref, query) => ref.watch(searchRepositoryProvider).search(query),
    );
