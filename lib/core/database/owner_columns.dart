import 'package:drift/drift.dart';

import '../domain/record_ref.dart';
import 'app_database.dart';

/// Maps a [RecordRef] to the owner columns of the shared tables. Throws
/// [ArgumentError] for a type the table cannot belong to.
extension OwnerColumns on RecordRef {
  Value<String?> _when(RecordType wanted) =>
      type == wanted ? Value(id) : const Value.absent();

  Never _unsupported() =>
      throw ArgumentError.value(type, 'type', 'Not supported by this table');

  Expression<bool> ownsNote($NotesTable t) => switch (type) {
    RecordType.opportunity => t.opportunityId,
    RecordType.milestone => t.milestoneId,
    RecordType.interview => t.interviewId,
    RecordType.round => t.roundId,
    RecordType.event => t.eventId,
    RecordType.deadline => t.deadlineId,
  }.equals(id);

  Expression<bool> ownsAttachment($AttachmentsTable t) => switch (type) {
    RecordType.opportunity => t.opportunityId,
    RecordType.interview => t.interviewId,
    RecordType.event => t.eventId,
    RecordType.deadline => t.deadlineId,
    _ => _unsupported(),
  }.equals(id);

  Expression<bool> ownsReminder($RemindersTable t) => switch (type) {
    RecordType.opportunity => t.opportunityId,
    RecordType.milestone => t.milestoneId,
    RecordType.interview => t.interviewId,
    RecordType.round => t.roundId,
    RecordType.event => t.eventId,
    RecordType.deadline => t.deadlineId,
  }.equals(id);

  NotesCompanion noteOwner() => NotesCompanion(
    opportunityId: _when(RecordType.opportunity),
    milestoneId: _when(RecordType.milestone),
    interviewId: _when(RecordType.interview),
    roundId: _when(RecordType.round),
    eventId: _when(RecordType.event),
    deadlineId: _when(RecordType.deadline),
  );

  AttachmentsCompanion attachmentOwner() => AttachmentsCompanion(
    opportunityId: _when(RecordType.opportunity),
    interviewId: _when(RecordType.interview),
    eventId: _when(RecordType.event),
    deadlineId: _when(RecordType.deadline),
  );

  RemindersCompanion reminderOwner() => RemindersCompanion(
    opportunityId: _when(RecordType.opportunity),
    milestoneId: _when(RecordType.milestone),
    interviewId: _when(RecordType.interview),
    roundId: _when(RecordType.round),
    eventId: _when(RecordType.event),
    deadlineId: _when(RecordType.deadline),
  );
}
