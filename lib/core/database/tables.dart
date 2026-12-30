import 'package:drift/drift.dart';

import '../../features/deadlines/domain/deadline_enums.dart';
import '../../features/events/domain/event_enums.dart';
import '../../features/interviews/domain/interview_enums.dart';
import '../../features/milestones/domain/milestone_enums.dart';
import '../../features/money/domain/money_category.dart';
import '../../features/opportunities/domain/opportunity_enums.dart';
import '../../features/reminders/domain/reminder_spec.dart';
import 'converters.dart';

// See docs/DATABASE_SCHEMA.md for the reasoning behind this schema.

abstract class _KeyedTable extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const InstantConverter())();
  IntColumn get updatedAt => integer().map(const InstantConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Opportunity')
@TableIndex(name: 'opportunities_status', columns: {#status})
@TableIndex(name: 'opportunities_category', columns: {#category})
class Opportunities extends _KeyedTable {
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get organizer => text().nullable()();
  TextColumn get category => textEnum<OpportunityCategory>()();
  TextColumn get description => text().nullable()();
  TextColumn get registrationUrl => text().nullable()();
  TextColumn get websiteUrl => text().nullable()();
  TextColumn get registeredOn =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get participationType => textEnum<ParticipationType>()();
  TextColumn get teamName => text().nullable()();
  TextColumn get projectTitle => text().nullable()();
  TextColumn get projectDescription => text().nullable()();
  TextColumn get status => textEnum<OpportunityStatus>()();
}

@TableIndex(name: 'team_members_opportunity', columns: {#opportunityId})
class TeamMembers extends Table {
  TextColumn get id => text()();
  TextColumn get opportunityId =>
      text().references(Opportunities, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'milestones_opportunity', columns: {#opportunityId})
@TableIndex(name: 'milestones_date', columns: {#date})
@TableIndex.sql(
  'CREATE UNIQUE INDEX milestones_one_registration ON milestones '
  "(opportunity_id) WHERE category = 'registrationDeadline'",
)
class Milestones extends _KeyedTable {
  TextColumn get opportunityId =>
      text().references(Opportunities, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get description => text().nullable()();
  TextColumn get category => textEnum<MilestoneCategory>()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get time => text().map(const LocalTimeConverter()).nullable()();
  TextColumn get state => textEnum<MilestoneState>()();
  IntColumn get completedAt =>
      integer().map(const InstantConverter()).nullable()();
}

@DataClassName('OpportunityStatusChange')
@TableIndex(name: 'opportunity_history_owner', columns: {#opportunityId})
class OpportunityStatusHistory extends Table {
  TextColumn get id => text()();
  TextColumn get opportunityId =>
      text().references(Opportunities, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => textEnum<OpportunityStatus>()();
  IntColumn get changedAt => integer().map(const InstantConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'interviews_status', columns: {#status})
class Interviews extends _KeyedTable {
  TextColumn get company => text().withLength(min: 1)();
  TextColumn get jobTitle => text().withLength(min: 1)();
  TextColumn get jobType => textEnum<JobType>()();
  TextColumn get appliedOn =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get status => textEnum<InterviewStatus>()();
  TextColumn get recruiterContact => text().nullable()();
  TextColumn get preparationNotes => text().nullable()();
  TextColumn get followUpOn =>
      text().map(const LocalDateConverter()).nullable()();
}

@TableIndex(name: 'interview_rounds_interview', columns: {#interviewId})
@TableIndex(name: 'interview_rounds_date', columns: {#date})
class InterviewRounds extends _KeyedTable {
  TextColumn get interviewId =>
      text().references(Interviews, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get kind => textEnum<RoundKind>()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get time => text().map(const LocalTimeConverter()).nullable()();
  TextColumn get mode => textEnum<InterviewMode>()();
  TextColumn get meetingUrl => text().nullable()();
  TextColumn get venue => text().nullable()();
  TextColumn get state => textEnum<RoundState>()();
  TextColumn get outcome => textEnum<RoundOutcome>()();
}

@DataClassName('ChecklistItem')
@TableIndex(name: 'checklist_interview', columns: {#interviewId})
class InterviewChecklistItems extends Table {
  TextColumn get id => text()();
  TextColumn get interviewId =>
      text().references(Interviews, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<ChecklistKind>()();
  TextColumn get label => text().withLength(min: 1)();
  BoolColumn get isDone => boolean()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('InterviewStatusChange')
@TableIndex(name: 'interview_history_owner', columns: {#interviewId})
class InterviewStatusHistory extends Table {
  TextColumn get id => text()();
  TextColumn get interviewId =>
      text().references(Interviews, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => textEnum<InterviewStatus>()();
  IntColumn get changedAt => integer().map(const InstantConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'events_date', columns: {#date})
class Events extends _KeyedTable {
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get category => textEnum<EventCategory>()();
  TextColumn get personOrOrganizer => text().nullable()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get startTime =>
      text().map(const LocalTimeConverter()).nullable()();
  TextColumn get endTime => text().map(const LocalTimeConverter()).nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get recurrence => textEnum<Recurrence>()();
  IntColumn get recurrenceInterval => integer()();
  IntColumn get recurrenceWeekdays => integer()();
  TextColumn get recurrenceUntil =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get leapDayRule => textEnum<LeapDayRule>()();

  /// Added in version 3.
  TextColumn get link => text().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (recurrence_interval > 0)',
    'CHECK (recurrence_weekdays BETWEEN 0 AND 127)',
  ];
}

@TableIndex(name: 'deadlines_date', columns: {#date})
@TableIndex(name: 'deadlines_status', columns: {#status})
class Deadlines extends _KeyedTable {
  TextColumn get title => text().withLength(min: 1)();
  TextColumn get description => text().nullable()();
  TextColumn get category => textEnum<DeadlineCategory>()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get time => text().map(const LocalTimeConverter()).nullable()();
  TextColumn get priority => textEnum<Priority>()();
  TextColumn get status => textEnum<DeadlineStatus>()();
  IntColumn get completedAt =>
      integer().map(const InstantConverter()).nullable()();

  /// Added in version 3.
  TextColumn get link => text().nullable()();
}

// Notes, attachments and reminders can belong to several record types. Each
// has one nullable foreign key per possible owner and a check that exactly one
// is set, so SQLite itself cascades deletes.

@TableIndex(name: 'notes_opportunity', columns: {#opportunityId})
@TableIndex(name: 'notes_milestone', columns: {#milestoneId})
@TableIndex(name: 'notes_interview', columns: {#interviewId})
@TableIndex(name: 'notes_round', columns: {#roundId})
@TableIndex(name: 'notes_event', columns: {#eventId})
@TableIndex(name: 'notes_deadline', columns: {#deadlineId})
class Notes extends _KeyedTable {
  TextColumn get opportunityId => text().nullable().references(
    Opportunities,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get milestoneId => text().nullable().references(
    Milestones,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get interviewId => text().nullable().references(
    Interviews,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get roundId => text().nullable().references(
    InterviewRounds,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get eventId =>
      text().nullable().references(Events, #id, onDelete: KeyAction.cascade)();
  TextColumn get deadlineId => text().nullable().references(
    Deadlines,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get body => text().withLength(min: 1)();

  @override
  List<String> get customConstraints => [
    'CHECK ((opportunity_id IS NOT NULL) + (milestone_id IS NOT NULL) + '
        '(interview_id IS NOT NULL) + (round_id IS NOT NULL) + '
        '(event_id IS NOT NULL) + (deadline_id IS NOT NULL) = 1)',
  ];
}

@TableIndex(name: 'attachments_opportunity', columns: {#opportunityId})
@TableIndex(name: 'attachments_interview', columns: {#interviewId})
@TableIndex(name: 'attachments_event', columns: {#eventId})
@TableIndex(name: 'attachments_deadline', columns: {#deadlineId})
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get opportunityId => text().nullable().references(
    Opportunities,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get interviewId => text().nullable().references(
    Interviews,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get eventId =>
      text().nullable().references(Events, #id, onDelete: KeyAction.cascade)();
  TextColumn get deadlineId => text().nullable().references(
    Deadlines,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// The name the user knows the file by.
  TextColumn get fileName => text().withLength(min: 1)();

  /// File name inside the attachments folder, unrelated to [fileName].
  TextColumn get storedName => text().unique()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  IntColumn get createdAt => integer().map(const InstantConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((opportunity_id IS NOT NULL) + (interview_id IS NOT NULL) + '
        '(event_id IS NOT NULL) + (deadline_id IS NOT NULL) = 1)',
  ];
}

@TableIndex(name: 'reminders_opportunity', columns: {#opportunityId})
@TableIndex(name: 'reminders_milestone', columns: {#milestoneId})
@TableIndex(name: 'reminders_interview', columns: {#interviewId})
@TableIndex(name: 'reminders_round', columns: {#roundId})
@TableIndex(name: 'reminders_event', columns: {#eventId})
@TableIndex(name: 'reminders_deadline', columns: {#deadlineId})
class Reminders extends Table {
  TextColumn get id => text()();

  /// Set for custom reminders about an opportunity as a whole. Those about its
  /// dates belong to the milestones. Added in version 2.
  TextColumn get opportunityId => text().nullable().references(
    Opportunities,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get milestoneId => text().nullable().references(
    Milestones,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Set for the follow-up date, and for custom reminders.
  TextColumn get interviewId => text().nullable().references(
    Interviews,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get roundId => text().nullable().references(
    InterviewRounds,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get eventId =>
      text().nullable().references(Events, #id, onDelete: KeyAction.cascade)();
  TextColumn get deadlineId => text().nullable().references(
    Deadlines,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get kind => textEnum<ReminderKind>()();

  /// What the user wants to be told, for a custom reminder. Added in version 2.
  TextColumn get message => text().nullable()();

  /// Days or minutes before, depending on [kind].
  IntColumn get amount => integer().nullable()();
  TextColumn get date => text().map(const LocalDateConverter()).nullable()();
  TextColumn get time => text().map(const LocalTimeConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK ((opportunity_id IS NOT NULL) + (milestone_id IS NOT NULL) + '
        '(interview_id IS NOT NULL) + (round_id IS NOT NULL) + '
        '(event_id IS NOT NULL) + (deadline_id IS NOT NULL) = 1)',
    // A check that evaluates to NULL passes, hence the explicit NOT NULLs.
    "CHECK ((kind = 'daysBefore' AND amount IS NOT NULL AND amount >= 0 "
        'AND time IS NOT NULL) OR '
        "(kind = 'minutesBefore' AND amount IS NOT NULL AND amount >= 0) OR "
        "(kind = 'absolute' AND date IS NOT NULL AND time IS NOT NULL))",
  ];
}

/// What Android has been asked to deliver. [reminderId] is deliberately not a
/// foreign key: a row must outlive its reminder until the alarm is cancelled.
class ScheduledNotifications extends Table {
  IntColumn get notificationId => integer().autoIncrement()();
  TextColumn get reminderId => text()();
  TextColumn get occurrenceDate => text().map(const LocalDateConverter())();

  IntColumn get fireAt => integer().map(const InstantConverter())();

  /// Fingerprint of the time, text and mode, to detect changes.
  TextColumn get signature => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {reminderId, occurrenceDate},
  ];
}

/// Money spent or received, in hundredths of the currency (paise, cents).
/// Added in version 5.
@DataClassName('MoneyEntry')
@TableIndex(name: 'money_entries_date', columns: {#date})
class MoneyEntries extends _KeyedTable {
  IntColumn get amount => integer()();
  TextColumn get category => textEnum<MoneyCategory>()();
  TextColumn get date => text().map(const LocalDateConverter())();

  /// The user's own words for what it was.
  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}

/// What was in the bank account when a month began, in hundredths. Added in
/// version 5.
class MonthlyBalances extends Table {
  /// The first day of the month.
  TextColumn get month => text().map(const LocalDateConverter())();
  IntColumn get amount => integer()();

  @override
  Set<Column> get primaryKey => {month};

  @override
  List<String> get customConstraints => ["CHECK (month LIKE '____-__-01')"];
}

class Settings extends Table {
  TextColumn get key => text()();

  /// JSON.
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
