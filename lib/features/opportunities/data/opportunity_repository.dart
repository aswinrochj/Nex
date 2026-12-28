import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/opportunity_enums.dart';
import '../domain/opportunity_views.dart';

abstract interface class OpportunityRepository {
  Stream<List<OpportunityDetails>> watchAll();
  Stream<OpportunityDetails?> watch(String id);
  Future<OpportunityDetails?> find(String id);

  /// Creates or updates an opportunity, its team, and the milestone that holds
  /// its registration deadline. A null deadline removes that milestone.
  ///
  /// Of [reminders], custom ones belong to the opportunity and the others to
  /// the registration deadline. Null leaves them alone, or uses the defaults
  /// for a new deadline.
  Future<void> save(
    Opportunity opportunity, {
    required List<String> teamMembers,
    required LocalDate? registrationDeadline,
    List<ReminderSpec>? reminders,
  });
  Future<void> setStatus(String id, OpportunityStatus status);

  /// Copies the opportunity with its team, milestones, reminders and notes, as
  /// a fresh entry. Attachments are not copied. Returns the new id.
  Future<String> duplicate(String id);
  Future<void> delete(String id);
}

class DriftOpportunityRepository implements OpportunityRepository {
  DriftOpportunityRepository(
    this._db,
    this._notes,
    this._reminders,
    this._settings,
    this._now,
  );

  final AppDatabase _db;
  final NoteRepository _notes;
  final ReminderRepository _reminders;
  final SettingsRepository _settings;
  final DateTime Function() _now;

  Iterable<TableInfo> get _tables => [
    _db.opportunities,
    _db.teamMembers,
    _db.milestones,
  ];

  Future<List<OpportunityDetails>> _load({String? id}) async {
    final opportunities = _db.select(_db.opportunities);
    final members = _db.select(_db.teamMembers)
      ..orderBy([(t) => OrderingTerm.asc(t.position)]);
    final milestones = _db.select(_db.milestones)
      ..orderBy([
        (t) => OrderingTerm.asc(t.date),
        (t) => OrderingTerm(expression: t.time, nulls: NullsOrder.first),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    if (id != null) {
      opportunities.where((t) => t.id.equals(id));
      members.where((t) => t.opportunityId.equals(id));
      milestones.where((t) => t.opportunityId.equals(id));
    }

    final membersOf = <String, List<TeamMember>>{};
    for (final row in await members.get()) {
      membersOf.putIfAbsent(row.opportunityId, () => []).add(row);
    }
    final milestonesOf = <String, List<Milestone>>{};
    for (final row in await milestones.get()) {
      milestonesOf.putIfAbsent(row.opportunityId, () => []).add(row);
    }
    return [
      for (final row in await opportunities.get())
        OpportunityDetails(
          opportunity: row,
          teamMembers: membersOf[row.id] ?? const [],
          milestones: milestonesOf[row.id] ?? const [],
        ),
    ];
  }

  @override
  Stream<List<OpportunityDetails>> watchAll() =>
      _db.watchTables(_tables, _load);

  @override
  Stream<OpportunityDetails?> watch(String id) =>
      _db.watchTables(_tables, () => find(id));

  @override
  Future<OpportunityDetails?> find(String id) async =>
      (await _load(id: id)).firstOrNull;

  @override
  Future<void> save(
    Opportunity opportunity, {
    required List<String> teamMembers,
    required LocalDate? registrationDeadline,
    List<ReminderSpec>? reminders,
  }) => _db.transaction(() async {
    final before = await find(opportunity.id);
    await _db.upsert(
      _db.opportunities,
      opportunity.copyWith(updatedAt: _now()),
    );
    if (before?.opportunity.status != opportunity.status) {
      await _recordStatus(opportunity.id, opportunity.status);
    }
    await _saveTeam(opportunity.id, teamMembers);
    await _saveRegistration(
      opportunity.id,
      before?.registrationDeadline,
      registrationDeadline,
    );
    if (reminders == null) return;
    await _reminders.replace(
      RecordRef(RecordType.opportunity, opportunity.id),
      reminders.where((spec) => spec.isCustom),
    );
    final deadline = (await find(opportunity.id))!.registrationDeadline;
    if (deadline != null) {
      final owner = RecordRef(RecordType.milestone, deadline.id);
      await _reminders.replace(owner, [
        ...reminders.where((spec) => !spec.isCustom),
        ...(await _reminders.read(owner)).where((spec) => spec.isCustom),
      ]);
    }
  });

  Future<void> _saveTeam(String id, List<String> names) async {
    await (_db.delete(
      _db.teamMembers,
    )..where((t) => t.opportunityId.equals(id))).go();
    final kept = names.map((n) => n.trim()).where((n) => n.isNotEmpty);
    for (final (index, name) in kept.indexed) {
      await _db
          .into(_db.teamMembers)
          .insert(
            TeamMember(
              id: newId(),
              opportunityId: id,
              name: name,
              position: index,
            ),
          );
    }
  }

  Future<void> _saveRegistration(
    String id,
    Milestone? existing,
    LocalDate? date,
  ) async {
    if (existing != null) {
      if (date == null) {
        await _db.delete(_db.milestones).delete(existing);
      } else if (date != existing.date) {
        await _db
            .update(_db.milestones)
            .replace(existing.copyWith(date: date, updatedAt: _now()));
      }
      return;
    }
    if (date == null) return;
    final milestone = Milestone(
      id: newId(),
      opportunityId: id,
      title: MilestoneCategory.registrationDeadline.label,
      category: MilestoneCategory.registrationDeadline,
      date: date,
      state: MilestoneState.pending,
      createdAt: _now(),
      updatedAt: _now(),
    );
    await _db.into(_db.milestones).insert(milestone);
    await _reminders.replace(
      RecordRef(RecordType.milestone, milestone.id),
      (await _settings.read()).remindersFor(ReminderGroup.opportunityDeadline),
    );
  }

  Future<void> _recordStatus(String id, OpportunityStatus status) => _db
      .into(_db.opportunityStatusHistory)
      .insert(
        OpportunityStatusChange(
          id: newId(),
          opportunityId: id,
          status: status,
          changedAt: _now(),
        ),
      );

  @override
  Future<void> setStatus(String id, OpportunityStatus status) =>
      _db.transaction(() async {
        final changed =
            await (_db.update(_db.opportunities)..where(
                  (t) => t.id.equals(id) & t.status.equalsValue(status).not(),
                ))
                .write(
                  OpportunitiesCompanion(
                    status: Value(status),
                    updatedAt: Value(_now()),
                  ),
                );
        if (changed > 0) await _recordStatus(id, status);
      });

  @override
  Future<String> duplicate(String id) => _db.transaction(() async {
    final source = (await find(id))!;
    final copyId = newId();
    final now = _now();
    await _db
        .into(_db.opportunities)
        .insert(
          source.opportunity.copyWith(
            id: copyId,
            name: '${source.opportunity.name} (copy)',
            status: OpportunityStatus.interested,
            registeredOn: const Value(null),
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _recordStatus(copyId, OpportunityStatus.interested);
    await _saveTeam(copyId, [for (final m in source.teamMembers) m.name]);
    for (final milestone in source.milestones) {
      final copy = milestone.copyWith(
        id: newId(),
        opportunityId: copyId,
        state: MilestoneState.pending,
        completedAt: const Value(null),
        createdAt: now,
        updatedAt: now,
      );
      await _db.into(_db.milestones).insert(copy);
      final from = RecordRef(RecordType.milestone, milestone.id);
      final to = RecordRef(RecordType.milestone, copy.id);
      await _reminders.replace(to, await _reminders.read(from));
      await _notes.writeSingle(to, await _notes.readSingle(from));
    }
    final from = RecordRef(RecordType.opportunity, id);
    final to = RecordRef(RecordType.opportunity, copyId);
    await _reminders.replace(to, await _reminders.read(from));
    final notes = await _notes.watch(from).first;
    for (final note in notes.reversed) {
      await _notes.add(to, note.body);
    }
    return copyId;
  });

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.opportunities)..where((t) => t.id.equals(id))).go();
}

final opportunityRepositoryProvider = Provider<OpportunityRepository>(
  (ref) => DriftOpportunityRepository(
    ref.watch(databaseProvider),
    ref.watch(noteRepositoryProvider),
    ref.watch(reminderRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
