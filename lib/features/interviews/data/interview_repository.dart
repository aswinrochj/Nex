import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../domain/interview_enums.dart';
import '../domain/interview_views.dart';

abstract interface class InterviewRepository {
  Stream<List<InterviewDetails>> watchAll();
  Stream<InterviewDetails?> watch(String id);
  Future<Interview?> find(String id);

  /// A follow-up date gets one reminder, on that morning. Null leaves the
  /// [customReminders] as they are.
  Future<void> save(Interview interview, {List<ReminderSpec>? customReminders});
  Future<void> setStatus(String id, InterviewStatus status);
  Future<void> delete(String id);

  Future<InterviewRound?> findRound(String id);
  Future<void> saveRound(
    InterviewRound round, {
    required List<ReminderSpec> reminders,
    required String notes,
  });
  Future<void> deleteRound(String id);

  Future<void> addChecklistItem(
    String interviewId,
    ChecklistKind kind,
    String label,
  );
  Future<void> setChecklistItemDone(String id, {required bool done});
  Future<void> deleteChecklistItem(String id);
}

class DriftInterviewRepository implements InterviewRepository {
  DriftInterviewRepository(this._db, this._notes, this._reminders, this._now);

  final AppDatabase _db;
  final NoteRepository _notes;
  final ReminderRepository _reminders;
  final DateTime Function() _now;

  Iterable<TableInfo> get _tables => [
    _db.interviews,
    _db.interviewRounds,
    _db.interviewChecklistItems,
  ];

  Future<List<InterviewDetails>> _load({String? id}) async {
    final interviews = _db.select(_db.interviews)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    final rounds = _db.select(_db.interviewRounds)
      ..orderBy([
        (t) => OrderingTerm.asc(t.date),
        (t) => OrderingTerm(expression: t.time, nulls: NullsOrder.first),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    final checklist = _db.select(_db.interviewChecklistItems)
      ..orderBy([(t) => OrderingTerm.asc(t.position)]);
    if (id != null) {
      interviews.where((t) => t.id.equals(id));
      rounds.where((t) => t.interviewId.equals(id));
      checklist.where((t) => t.interviewId.equals(id));
    }

    final roundsOf = <String, List<InterviewRound>>{};
    for (final row in await rounds.get()) {
      roundsOf.putIfAbsent(row.interviewId, () => []).add(row);
    }
    final checklistOf = <String, List<ChecklistItem>>{};
    for (final row in await checklist.get()) {
      checklistOf.putIfAbsent(row.interviewId, () => []).add(row);
    }
    return [
      for (final row in await interviews.get())
        InterviewDetails(
          interview: row,
          rounds: roundsOf[row.id] ?? const [],
          checklist: checklistOf[row.id] ?? const [],
        ),
    ];
  }

  @override
  Stream<List<InterviewDetails>> watchAll() => _db.watchTables(_tables, _load);

  @override
  Stream<InterviewDetails?> watch(String id) =>
      _db.watchTables(_tables, () async => (await _load(id: id)).firstOrNull);

  @override
  Future<Interview?> find(String id) => (_db.select(
    _db.interviews,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Future<void> save(
    Interview interview, {
    List<ReminderSpec>? customReminders,
  }) => _db.transaction(() async {
    final before = await find(interview.id);
    await _db.upsert(_db.interviews, interview.copyWith(updatedAt: _now()));
    if (before?.status != interview.status) {
      await _recordStatus(interview.id, interview.status);
    }
    final owner = RecordRef(RecordType.interview, interview.id);
    await _reminders.replace(owner, [
      if (interview.followUpOn != null)
        const ReminderSpec.daysBefore(0, LocalTime(9, 0)),
      ...customReminders ??
          (await _reminders.read(owner)).where((spec) => spec.isCustom),
    ]);
  });

  Future<void> _recordStatus(String id, InterviewStatus status) => _db
      .into(_db.interviewStatusHistory)
      .insert(
        InterviewStatusChange(
          id: newId(),
          interviewId: id,
          status: status,
          changedAt: _now(),
        ),
      );

  @override
  Future<void> setStatus(String id, InterviewStatus status) =>
      _db.transaction(() async {
        final changed =
            await (_db.update(_db.interviews)..where(
                  (t) => t.id.equals(id) & t.status.equalsValue(status).not(),
                ))
                .write(
                  InterviewsCompanion(
                    status: Value(status),
                    updatedAt: Value(_now()),
                  ),
                );
        if (changed > 0) await _recordStatus(id, status);
      });

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.interviews)..where((t) => t.id.equals(id))).go();

  @override
  Future<InterviewRound?> findRound(String id) => (_db.select(
    _db.interviewRounds,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Future<void> saveRound(
    InterviewRound round, {
    required List<ReminderSpec> reminders,
    required String notes,
  }) => _db.transaction(() async {
    await _db.upsert(_db.interviewRounds, round.copyWith(updatedAt: _now()));
    final ref = RecordRef(RecordType.round, round.id);
    await _reminders.replace(ref, reminders);
    await _notes.writeSingle(ref, notes);
  });

  @override
  Future<void> deleteRound(String id) =>
      (_db.delete(_db.interviewRounds)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> addChecklistItem(
    String interviewId,
    ChecklistKind kind,
    String label,
  ) => _db.transaction(() async {
    final items = _db.interviewChecklistItems;
    final last = items.position.max();
    final query = _db.selectOnly(items)
      ..addColumns([last])
      ..where(items.interviewId.equals(interviewId));
    final position = (await query.getSingle()).read(last) ?? -1;
    await _db
        .into(items)
        .insert(
          ChecklistItem(
            id: newId(),
            interviewId: interviewId,
            kind: kind,
            label: label.trim(),
            isDone: false,
            position: position + 1,
          ),
        );
  });

  @override
  Future<void> setChecklistItemDone(String id, {required bool done}) =>
      (_db.update(_db.interviewChecklistItems)..where((t) => t.id.equals(id)))
          .write(InterviewChecklistItemsCompanion(isDone: Value(done)));

  @override
  Future<void> deleteChecklistItem(String id) => (_db.delete(
    _db.interviewChecklistItems,
  )..where((t) => t.id.equals(id))).go();
}

final interviewRepositoryProvider = Provider<InterviewRepository>(
  (ref) => DriftInterviewRepository(
    ref.watch(databaseProvider),
    ref.watch(noteRepositoryProvider),
    ref.watch(reminderRepositoryProvider),
    ref.watch(clockProvider),
  ),
);

final interviewsProvider = StreamProvider.autoDispose<List<InterviewDetails>>(
  (ref) => ref.watch(interviewRepositoryProvider).watchAll(),
);

final interviewProvider = StreamProvider.autoDispose
    .family<InterviewDetails?, String>(
      (ref, id) => ref.watch(interviewRepositoryProvider).watch(id),
    );
