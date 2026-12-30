import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/backup/backup_service.dart';
import 'package:productivity_app/core/database/app_database.dart';
import 'package:productivity_app/core/domain/local_date.dart';
import 'package:productivity_app/core/notifications/notification_gateway.dart';
import 'package:productivity_app/core/notifications/notification_scheduler.dart';
import 'package:productivity_app/core/security/app_lock.dart';
import 'package:productivity_app/core/security/sealer.dart';
import 'package:productivity_app/features/agenda/data/agenda_repository.dart';
import 'package:productivity_app/features/attachments/data/attachment_repository.dart';
import 'package:productivity_app/features/attachments/data/attachment_store.dart';
import 'package:productivity_app/features/deadlines/data/deadline_repository.dart';
import 'package:productivity_app/features/deadlines/domain/deadline_enums.dart';
import 'package:productivity_app/features/events/data/event_repository.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/interviews/data/interview_repository.dart';
import 'package:productivity_app/features/interviews/domain/interview_enums.dart';
import 'package:productivity_app/features/milestones/data/milestone_repository.dart';
import 'package:productivity_app/features/milestones/domain/milestone_enums.dart';
import 'package:productivity_app/features/money/data/money_repository.dart';
import 'package:productivity_app/features/money/domain/money_category.dart';
import 'package:productivity_app/features/notes/data/note_repository.dart';
import 'package:productivity_app/features/opportunities/data/opportunity_repository.dart';
import 'package:productivity_app/features/opportunities/domain/opportunity_enums.dart';
import 'package:productivity_app/features/reminders/data/reminder_repository.dart';
import 'package:productivity_app/features/settings/data/settings_repository.dart';
import 'package:productivity_app/features/smart_import/data/import_repository.dart';

LocalDate d(String text) => LocalDate.parse(text);
LocalTime t(String text) => LocalTime.parse(text);

/// Stands in for Android's alarms.
class FakeGateway implements NotificationGateway {
  final scheduled = <int, NotificationRequest>{};
  final cancelled = <int>[];
  NotificationAccess allowed = (notifications: true, exactAlarms: true);
  String zone = 'Asia/Kolkata';

  /// How far a new [zone] moves every wall-clock time.
  Duration offset = Duration.zero;
  bool rejectExact = false;
  bool rejectAll = false;
  int scheduleCalls = 0;
  int tests = 0;

  /// Delivers everything due by [now], as Android would.
  void deliver(DateTime now) =>
      scheduled.removeWhere((_, request) => !request.fireAt.isAfter(now));

  @override
  Future<void> initialize({void Function(String?)? onOpen}) async {}
  @override
  Future<String?> launchPayload() async => null;
  @override
  Future<String> refreshTimeZone() async => zone;
  @override
  DateTime toInstant(DateTime wallClock) => wallClock.toUtc().add(offset);
  @override
  Future<NotificationAccess> access() async => allowed;
  @override
  Future<void> requestNotifications() async =>
      allowed = (notifications: true, exactAlarms: allowed.exactAlarms);
  @override
  Future<void> requestExactAlarms() async =>
      allowed = (notifications: allowed.notifications, exactAlarms: true);
  @override
  Future<void> schedule(NotificationRequest request) async {
    scheduleCalls++;
    if (rejectAll || (rejectExact && request.exact)) {
      throw PlatformException(code: 'exact_alarms_not_permitted');
    }
    scheduled[request.id] = request;
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.remove(id);
  }

  @override
  Future<Set<int>> pendingIds() async => scheduled.keys.toSet();
  @override
  Future<void> showTest() async => tests++;
  @override
  Future<void> scheduleTest() async => tests++;
}

/// All repositories on an in-memory database, with a clock that tests move.
class TestEnvironment {
  TestEnvironment({DateTime? now, AppDatabase? database})
    : now = now ?? DateTime(2026, 3, 5, 8),
      db =
          database ??
          AppDatabase(
            DatabaseConnection(
              NativeDatabase.memory(),
              // Otherwise a timer outlives each widget test.
              closeStreamsSynchronously: true,
            ),
          ) {
    addTearDown(() async {
      // Not awaited: it never completes in the fake time of a widget test
      // that failed, which would hide the failure behind a timeout.
      unawaited(db.close());
      await root.delete(recursive: true);
    });
  }

  DateTime now;
  final AppDatabase db;
  final gateway = FakeGateway();
  final Directory root = Directory.systemTemp.createTempSync('app_test');

  /// Every environment is a phone of its own, with its own key.
  final sealer = Sealer(randomBytes(Sealer.keyLength));

  DateTime clock() => now;

  late final notes = DriftNoteRepository(db, clock);
  late final reminders = DriftReminderRepository(db);
  late final settings = DriftSettingsRepository(db);
  late final milestones = DriftMilestoneRepository(db, notes, reminders, clock);
  late final opportunities = DriftOpportunityRepository(
    db,
    notes,
    reminders,
    settings,
    clock,
  );
  late final events = DriftEventRepository(db, notes, reminders, clock);
  late final deadlines = DriftDeadlineRepository(db, notes, reminders, clock);
  late final interviews = DriftInterviewRepository(db, notes, reminders, clock);
  late final agenda = DriftAgendaRepository(db);
  late final money = DriftMoneyRepository(db, clock);
  late final imports = ImportRepository(
    db: db,
    opportunities: opportunities,
    milestones: milestones,
    events: events,
    notes: notes,
    settings: settings,
    now: clock,
  );
  late final store = AttachmentStore(
    Directory('${root.path}/attachments'),
    sealer,
  );
  late final lockFile = AppLockFile(File('${root.path}/app-lock'));
  late final attachments = DriftAttachmentRepository(db, store, clock);
  late final scheduler = NotificationScheduler(
    database: db,
    agenda: agenda,
    settings: settings,
    gateway: gateway,
    now: clock,
  );
  late final backup = BackupService(
    database: db,
    sealer: sealer,
    store: store,
    attachments: attachments,
    settings: settings,
    directory: Directory('${root.path}/backups'),
    temporary: Directory('${root.path}/tmp'),
    appName: 'Test App',
    now: clock,
  );

  Opportunity opportunity({
    String id = 'o1',
    String name = 'Smart India Hackathon',
    OpportunityStatus status = OpportunityStatus.interested,
    OpportunityCategory category = OpportunityCategory.hackathon,
    LocalDate? registeredOn,
  }) => Opportunity(
    id: id,
    name: name,
    category: category,
    status: status,
    registeredOn: registeredOn,
    participationType: ParticipationType.team,
    createdAt: now,
    updatedAt: now,
  );

  Milestone milestone({
    String id = 'm1',
    String opportunityId = 'o1',
    String title = 'Round 1',
    MilestoneCategory category = MilestoneCategory.round,
    String date = '2026-04-01',
    String? time,
    MilestoneState state = MilestoneState.pending,
  }) => Milestone(
    id: id,
    opportunityId: opportunityId,
    title: title,
    category: category,
    date: d(date),
    time: time == null ? null : t(time),
    state: state,
    createdAt: now,
    updatedAt: now,
  );

  Event event({
    String id = 'e1',
    String name = "Asha's birthday",
    EventCategory category = EventCategory.birthday,
    String date = '2000-03-20',
    Recurrence recurrence = Recurrence.yearly,
    String? time,
  }) => Event(
    id: id,
    name: name,
    category: category,
    date: d(date),
    startTime: time == null ? null : t(time),
    recurrence: recurrence,
    recurrenceInterval: 1,
    recurrenceWeekdays: 0,
    leapDayRule: LeapDayRule.feb28,
    createdAt: now,
    updatedAt: now,
  );

  Deadline deadline({
    String id = 'd1',
    String title = 'Lab report',
    String date = '2026-03-15',
    DeadlineStatus status = DeadlineStatus.pending,
    Priority priority = Priority.medium,
  }) => Deadline(
    id: id,
    title: title,
    category: DeadlineCategory.assignment,
    date: d(date),
    priority: priority,
    status: status,
    createdAt: now,
    updatedAt: now,
  );

  MoneyEntry moneyEntry({
    String id = 'x1',
    int amount = 25000,
    MoneyCategory category = MoneyCategory.food,
    String date = '2026-03-04',
    String? note,
  }) => MoneyEntry(
    id: id,
    amount: amount,
    category: category,
    date: d(date),
    note: note,
    createdAt: now,
    updatedAt: now,
  );

  Interview interview({
    String id = 'i1',
    String company = 'Acme',
    InterviewStatus status = InterviewStatus.applied,
    String? followUpOn,
  }) => Interview(
    id: id,
    company: company,
    jobTitle: 'Engineer',
    jobType: JobType.fullTime,
    status: status,
    followUpOn: followUpOn == null ? null : d(followUpOn),
    createdAt: now,
    updatedAt: now,
  );

  InterviewRound round({
    String id = 'r1',
    String interviewId = 'i1',
    String title = 'Technical',
    RoundKind kind = RoundKind.interview,
    String date = '2026-03-10',
    String? time = '15:00',
    RoundState state = RoundState.scheduled,
    RoundOutcome outcome = RoundOutcome.pending,
  }) => InterviewRound(
    id: id,
    interviewId: interviewId,
    title: title,
    kind: kind,
    date: d(date),
    time: time == null ? null : t(time),
    mode: InterviewMode.online,
    state: state,
    outcome: outcome,
    createdAt: now,
    updatedAt: now,
  );
}

const testPassword = 'correct horse';

class FakeAuthenticator implements Authenticator {
  AuthResult result = AuthResult.success;
  int asked = 0;
  bool? hidden;

  @override
  Future<AuthResult> authenticate(String reason) async {
    asked++;
    return result;
  }

  @override
  Future<void> hideInRecents({required bool hide}) async => hidden = hide;
}
