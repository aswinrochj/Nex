import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/utilities/ids.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/event_enums.dart';
import '../../milestones/data/milestone_repository.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../../notes/data/note_repository.dart';
import '../../opportunities/data/opportunity_repository.dart';
import '../../opportunities/domain/opportunity_enums.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/extracted_details.dart';
import '../domain/import_draft.dart';

/// Saves a checked import through the same repositories as the forms, so that
/// reminders, the calendar, analytics and backups treat it like any record.
class ImportRepository {
  ImportRepository({
    required this._db,
    required this._opportunities,
    required this._milestones,
    required this._events,
    required this._notes,
    required this._settings,
    required this._now,
  });

  final AppDatabase _db;
  final OpportunityRepository _opportunities;
  final MilestoneRepository _milestones;
  final EventRepository _events;
  final NoteRepository _notes;
  final SettingsRepository _settings;
  final DateTime Function() _now;

  Future<List<PossibleDuplicate>> findDuplicates(ImportDraft draft) async {
    final wanted = Fingerprint(
      name: draft.name,
      organizer: draft.organizer,
      date: (draft.event ?? draft.dates.firstOrNull)?.date,
      links: [draft.registrationUrl, draft.websiteUrl],
    );
    final found = <PossibleDuplicate>[];
    void check(RecordRef ref, Fingerprint other) {
      final reasons = wanted.compare(other);
      if (reasons.isNotEmpty) {
        found.add(PossibleDuplicate(ref, other.name, reasons));
      }
    }

    final milestones = <String, List<Milestone>>{};
    final byDate = _db.select(_db.milestones)
      ..orderBy([(t) => OrderingTerm.asc(t.date)]);
    for (final m in await byDate.get()) {
      milestones.putIfAbsent(m.opportunityId, () => []).add(m);
    }
    for (final o in await _db.select(_db.opportunities).get()) {
      final dates = milestones[o.id] ?? const [];
      final event = dates
          .where((m) => m.category == MilestoneCategory.finalEvent)
          .firstOrNull;
      check(
        RecordRef(RecordType.opportunity, o.id),
        Fingerprint(
          name: o.name,
          organizer: o.organizer,
          date: (event ?? dates.firstOrNull)?.date,
          links: [o.registrationUrl, o.websiteUrl],
        ),
      );
    }
    for (final e in await _db.select(_db.events).get()) {
      check(
        RecordRef(RecordType.event, e.id),
        Fingerprint(
          name: e.name,
          organizer: e.personOrOrganizer,
          date: e.date,
          links: [e.link],
        ),
      );
    }
    found.sort((a, b) => b.reasons.length - a.reasons.length);
    return found;
  }

  /// Saves [draft] as a new record. All of it is saved, or nothing.
  Future<RecordRef> saveNew(ImportDraft draft) => _db.transaction(
    () => draft.type == RecordType.event
        ? _newEvent(draft)
        : _newOpportunity(draft),
  );

  /// Adds what [draft] knows to an existing record of the same type. It fills
  /// empty fields and adds new dates. Nothing that is there is changed.
  Future<RecordRef> addTo(String id, ImportDraft draft) => _db.transaction(
    () => draft.type == RecordType.event
        ? _addToEvent(id, draft)
        : _addToOpportunity(id, draft),
  );

  Future<RecordRef> _newOpportunity(ImportDraft draft) async {
    final id = newId();
    final now = _now();
    await _opportunities.save(
      Opportunity(
        id: id,
        name: draft.name,
        organizer: draft.organizer,
        category: draft.category,
        description: _join([
          draft.details,
          if (draft.location != null) 'Location: ${draft.location}',
        ]),
        registrationUrl: draft.registrationUrl,
        websiteUrl: draft.websiteUrl,
        participationType: draft.isTeam
            ? ParticipationType.team
            : ParticipationType.individual,
        status: OpportunityStatus.interested,
        createdAt: now,
        updatedAt: now,
      ),
      teamMembers: const [],
      registrationDeadline: null,
    );
    await _addDates(id, draft);
    return _keepText(RecordRef(RecordType.opportunity, id), draft);
  }

  Future<RecordRef> _addToOpportunity(String id, ImportDraft draft) async {
    final existing = await _opportunities.find(id);
    if (existing == null) throw _gone;
    final o = existing.opportunity;
    await _db.upsert(
      _db.opportunities,
      Opportunity(
        id: o.id,
        name: o.name,
        organizer: o.organizer ?? draft.organizer,
        category: o.category,
        description:
            o.description ??
            _join([
              draft.details,
              if (draft.location != null) 'Location: ${draft.location}',
            ]),
        registrationUrl: o.registrationUrl ?? draft.registrationUrl,
        websiteUrl: o.websiteUrl ?? draft.websiteUrl,
        registeredOn: o.registeredOn,
        participationType: o.participationType,
        teamName: o.teamName,
        projectTitle: o.projectTitle,
        projectDescription: o.projectDescription,
        status: o.status,
        createdAt: o.createdAt,
        updatedAt: _now(),
      ),
    );
    await _addDates(id, draft, existing: existing.milestones);
    return _keepText(RecordRef(RecordType.opportunity, id), draft);
  }

  Future<void> _addDates(
    String opportunityId,
    ImportDraft draft, {
    List<Milestone> existing = const [],
  }) async {
    final settings = await _settings.read();
    var hasRegistration = existing.any(
      (m) => m.category == MilestoneCategory.registrationDeadline,
    );
    for (final date in draft.dates) {
      var category = date.kind.category;
      if (existing.any((m) => m.category == category && m.date == date.date)) {
        continue;
      }
      if (category == MilestoneCategory.registrationDeadline) {
        // There can be one. Another is an ordinary deadline.
        if (hasRegistration) category = MilestoneCategory.submissionDeadline;
        hasRegistration = true;
      }
      await _milestones.save(
        Milestone(
          id: newId(),
          opportunityId: opportunityId,
          title: date.title,
          description: _join([
            if (date.endDate != null) 'Until ${formatDate(date.endDate!)}',
            if (date.endTime != null) 'Ends at ${formatTime(date.endTime!)}',
            if (date.kind == DateKind.event) draft.location,
          ]),
          category: category,
          date: date.date,
          time: date.time,
          state: MilestoneState.pending,
          createdAt: _now(),
          updatedAt: _now(),
        ),
        reminders: settings.remindersFor(ReminderGroup.forMilestone(category)),
        notes: '',
      );
    }
  }

  Future<RecordRef> _newEvent(ImportDraft draft) async {
    final id = newId();
    final now = _now();
    final main = draft.event ?? draft.dates.first;
    final yearly = draft.eventCategory.repeatsYearly;
    await _events.save(
      Event(
        id: id,
        name: draft.name,
        category: draft.eventCategory,
        personOrOrganizer: draft.organizer,
        date: main.date,
        startTime: main.time,
        endTime: main.time == null ? null : main.endTime,
        location: draft.location,
        link: draft.registrationUrl ?? draft.websiteUrl,
        description: _join([
          draft.details,
          if (main.endDate != null) 'Until ${formatDate(main.endDate!)}',
          for (final other in draft.dates)
            if (other != main)
              '${other.title}: ${formatDateTime(other.date, other.time)}',
          if (draft.registrationUrl != null) draft.websiteUrl,
        ]),
        recurrence: yearly ? Recurrence.yearly : Recurrence.none,
        recurrenceInterval: 1,
        recurrenceWeekdays: 0,
        leapDayRule: LeapDayRule.feb28,
        createdAt: now,
        updatedAt: now,
      ),
      reminders: (await _settings.read()).remindersFor(
        ReminderGroup.forEvent(draft.eventCategory),
      ),
      notes: draft.originalText ?? '',
    );
    return RecordRef(RecordType.event, id);
  }

  Future<RecordRef> _addToEvent(String id, ImportDraft draft) async {
    final e = await _events.find(id);
    if (e == null) throw _gone;
    final ref = RecordRef(RecordType.event, id);
    final main = draft.event ?? draft.dates.first;
    final isSameDay = main.date == e.date;
    final start = e.startTime ?? (isSameDay ? main.time : null);
    await _db.upsert(
      _db.events,
      Event(
        id: e.id,
        name: e.name,
        category: e.category,
        personOrOrganizer: e.personOrOrganizer ?? draft.organizer,
        date: e.date,
        startTime: start,
        endTime: e.endTime ?? (e.startTime == null ? main.endTime : null),
        location: e.location ?? draft.location,
        link: e.link ?? draft.registrationUrl ?? draft.websiteUrl,
        description:
            e.description ??
            _join([
              draft.details,
              if (!isSameDay)
                'Date in the imported text: ${formatDate(main.date)}',
            ]),
        recurrence: e.recurrence,
        recurrenceInterval: e.recurrenceInterval,
        recurrenceWeekdays: e.recurrenceWeekdays,
        recurrenceUntil: e.recurrenceUntil,
        leapDayRule: e.leapDayRule,
        createdAt: e.createdAt,
        updatedAt: _now(),
      ),
    );
    final text = draft.originalText;
    if (text != null) {
      // Events have one notes field.
      final notes = await _notes.readSingle(ref);
      await _notes.writeSingle(ref, _join([notes, text], gap: '\n\n') ?? '');
    }
    return ref;
  }

  Future<RecordRef> _keepText(RecordRef ref, ImportDraft draft) async {
    final text = draft.originalText;
    if (text != null && text.trim().isNotEmpty) await _notes.add(ref, text);
    return ref;
  }

  static const _gone = AppException(
    'That entry was deleted. Save this one separately.',
  );

  static String? _join(Iterable<String?> parts, {String gap = '\n'}) {
    final text = [
      for (final part in parts)
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ].join(gap);
    return text.isEmpty ? null : text;
  }
}

final importRepositoryProvider = Provider<ImportRepository>(
  (ref) => ImportRepository(
    db: ref.watch(databaseProvider),
    opportunities: ref.watch(opportunityRepositoryProvider),
    milestones: ref.watch(milestoneRepositoryProvider),
    events: ref.watch(eventRepositoryProvider),
    notes: ref.watch(noteRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    now: ref.watch(clockProvider),
  ),
);
