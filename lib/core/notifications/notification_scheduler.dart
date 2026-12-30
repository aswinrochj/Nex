import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/agenda/data/agenda_repository.dart';
import '../../features/reminders/data/reminder_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import '../database/app_database.dart';
import '../domain/local_date.dart';
import '../domain/record_ref.dart';
import '../utilities/clock.dart';
import 'notification_gateway.dart';
import 'reminder_planner.dart';

@immutable
class SchedulerStatus {
  const SchedulerStatus({
    this.access,
    this.scheduled = 0,
    this.waiting = 0,
    this.error,
  });

  /// Null until the first sync has finished.
  final NotificationAccess? access;

  /// Reminders handed to Android.
  final int scheduled;

  /// Later reminders held back by [NotificationScheduler.maxPending].
  final int waiting;
  final String? error;
}

/// Keeps Android's pending notifications equal to what the records call for.
///
/// Nothing else schedules or cancels notifications. Every change to a record,
/// including a restore, leads to a [sync], which compares and repairs.
class NotificationScheduler {
  NotificationScheduler({
    required AppDatabase database,
    required this._agenda,
    required this._settings,
    required this._gateway,
    required this._now,
  }) : _db = database;

  /// Some phones reject more than 500 alarms per app. The next one of every
  /// reminder is scheduled, then the nearest of the others, and the rest follow
  /// when the app is next opened.
  static const maxPending = 250;

  final AppDatabase _db;
  final AgendaRepository _agenda;
  final SettingsRepository _settings;
  final NotificationGateway _gateway;
  final DateTime Function() _now;

  Future<void> _queue = Future.value();

  /// Runs after any sync already in progress. With [force], everything is
  /// handed to Android again, which repairs alarms the system has dropped.
  Future<SchedulerStatus> sync({bool force = false}) {
    final result = _queue.then((_) => _sync(force: force));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// The next time each reminder will fire, soonest first, with its details.
  Future<List<PlannedNotification>> upcoming() async {
    final now = _now().toUtc();
    final seen = <String>{};
    return [
      for (final item in await _plan(hideDetails: false))
        if (_gateway.toInstant(item.fireAt).isAfter(now) &&
            seen.add(item.key.reminderId))
          item,
    ];
  }

  Future<List<PlannedNotification>> _plan({required bool hideDetails}) async {
    final today = LocalDate.of(_now());
    final items = await _agenda.load((
      from: today.addDays(-366),
      to: today.addDays(400),
    ));
    final rows = await _db.select(_db.reminders).get();
    final reminders = [
      for (final row in rows)
        (id: row.id, owner: _ownerOf(row), spec: row.spec),
    ];
    final records = planNotifications(
      items: items,
      subjects: await _agenda.subjects({
        for (final reminder in reminders)
          if (reminder.spec.isCustom) reminder.owner,
      }),
      reminders: reminders,
      hideDetails: hideDetails,
    );
    return [...records, ...await _balanceQuestions(today, hideDetails)]
      ..sort((a, b) => a.fireAt.compareTo(b.fireAt));
  }

  /// Only for people who use the Money section.
  Future<List<PlannedNotification>> _balanceQuestions(
    LocalDate today,
    bool hideDetails,
  ) async {
    if (!(await _settings.read()).money.asksMonthly) return const [];
    final balances = await _db.select(_db.monthlyBalances).get();
    if (balances.isEmpty) {
      final entries = await (_db.select(_db.moneyEntries)..limit(1)).get();
      if (entries.isEmpty) return const [];
    }
    return planBalanceQuestions(
      today: today,
      answered: {for (final row in balances) row.month},
      hideDetails: hideDetails,
    );
  }

  static RecordRef _ownerOf(Reminder row) => switch (row) {
    Reminder(:final opportunityId?) => RecordRef(
      RecordType.opportunity,
      opportunityId,
    ),
    Reminder(:final milestoneId?) => RecordRef(
      RecordType.milestone,
      milestoneId,
    ),
    Reminder(:final interviewId?) => RecordRef(
      RecordType.interview,
      interviewId,
    ),
    Reminder(:final roundId?) => RecordRef(RecordType.round, roundId),
    Reminder(:final eventId?) => RecordRef(RecordType.event, eventId),
    _ => RecordRef(RecordType.deadline, row.deadlineId!),
  };

  Future<SchedulerStatus> _sync({required bool force}) async {
    final zone = await _gateway.refreshTimeZone();
    final access = await _gateway.access();
    final now = _now().toUtc();

    // The next delivery of every reminder comes first, so that daily alerts
    // cannot push out a deadline that is far away.
    final next = <String, PlannedNotification>{};
    final later = <PlannedNotification>[];
    final due = <DeliveryKey>{};
    final hideDetails = (await _settings.read()).hideNotificationDetails;
    for (final item in await _plan(hideDetails: hideDetails)) {
      if (!_gateway.toInstant(item.fireAt).isAfter(now)) {
        due.add(item.key);
      } else if (next.containsKey(item.key.reminderId)) {
        later.add(item);
      } else {
        next[item.key.reminderId] = item;
      }
    }
    final wanted = {
      for (final item in [...next.values, ...later].take(maxPending))
        item.key: item,
    };
    final waiting = next.length + later.length - wanted.length;

    final pending = await _gateway.pendingIds();
    final ledger = {
      for (final row in await _db.select(_db.scheduledNotifications).get())
        (reminderId: row.reminderId, occurrence: row.occurrenceDate): row,
    };

    final known = {for (final row in ledger.values) row.notificationId};
    for (final id in pending.difference(known)) {
      await _gateway.cancel(id);
    }
    for (final MapEntry(:key, value: row) in ledger.entries) {
      if (wanted.containsKey(key)) continue;
      final passed = !row.fireAt.isAfter(now);
      final delivered = passed && !pending.contains(row.notificationId);
      // Inexact alarms can be late. Leave one that is due but not shown yet.
      // An alarm still in the future is stale: the time was moved into the
      // past, by an edit or by a new time zone.
      if (passed && !delivered && due.contains(key)) continue;
      // Cancelling also removes a visible notification, so do not cancel one
      // that has been delivered.
      if (!delivered) await _gateway.cancel(row.notificationId);
      await _db.delete(_db.scheduledNotifications).delete(row);
    }

    var scheduled = 0;
    Object? failure;
    for (final MapEntry(:key, value: item) in wanted.entries) {
      final exact = item.exact && access.exactAlarms;
      final signature = [
        item.fireAt.toIso8601String(),
        zone,
        exact,
        item.payload,
        item.title,
        item.body,
      ].join('|');
      final row = ledger[key];
      if (!force &&
          row != null &&
          row.signature == signature &&
          pending.contains(row.notificationId)) {
        scheduled++;
        continue;
      }
      try {
        final id = row?.notificationId ?? await _reserve(item);
        await _schedule(id, item, exact: exact);
        await (_db.update(
          _db.scheduledNotifications,
        )..where((t) => t.notificationId.equals(id))).write(
          ScheduledNotificationsCompanion(
            fireAt: Value(_gateway.toInstant(item.fireAt)),
            signature: Value(signature),
          ),
        );
        scheduled++;
      } on PlatformException catch (error) {
        failure = error;
      }
    }
    return SchedulerStatus(
      access: access,
      scheduled: scheduled,
      waiting: waiting,
      error: failure == null
          ? null
          : '${wanted.length - scheduled} of ${wanted.length} reminders could '
                'not be scheduled. Reopen the app to try again.',
    );
  }

  /// Writes the ledger row first, so an alarm can never exist without one.
  Future<int> _reserve(PlannedNotification item) => _db
      .into(_db.scheduledNotifications)
      .insert(
        ScheduledNotificationsCompanion.insert(
          reminderId: item.key.reminderId,
          occurrenceDate: item.key.occurrence,
          fireAt: _gateway.toInstant(item.fireAt),
          signature: '',
        ),
      );

  Future<void> _schedule(
    int id,
    PlannedNotification item, {
    required bool exact,
  }) async {
    NotificationRequest request({required bool exact}) => NotificationRequest(
      id: id,
      title: item.title,
      body: item.body,
      payload: item.payload,
      fireAt: item.fireAt,
      exact: exact,
    );
    try {
      await _gateway.schedule(request(exact: exact));
    } on PlatformException {
      if (!exact) rethrow;
      // Permission for exact alarms was withdrawn a moment ago.
      await _gateway.schedule(request(exact: false));
    }
  }
}

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => NotificationScheduler(
    database: ref.watch(databaseProvider),
    agenda: ref.watch(agendaRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    gateway: ref.watch(notificationGatewayProvider),
    now: ref.watch(clockProvider),
  ),
);

/// The tables that decide which reminders fire.
List<TableInfo> _sources(AppDatabase db) => [
  db.opportunities,
  db.milestones,
  db.interviews,
  db.interviewRounds,
  db.events,
  db.deadlines,
  db.reminders,
  db.moneyEntries,
  db.monthlyBalances,
];

final upcomingRemindersProvider =
    StreamProvider.autoDispose<List<PlannedNotification>>((ref) {
      ref.watch(currentTimeProvider); // Drops those that have fired since.
      final db = ref.watch(databaseProvider);
      final scheduler = ref.watch(notificationSchedulerProvider);
      return db.watchTables(_sources(db), scheduler.upcoming);
    });

/// Syncs at startup, when the app is opened again, and after every change.
/// Its state is what Settings shows.
final schedulerStatusProvider =
    NotifierProvider<SchedulerStatusNotifier, SchedulerStatus>(
      SchedulerStatusNotifier.new,
    );

class SchedulerStatusNotifier extends Notifier<SchedulerStatus> {
  Timer? _debounce;

  @override
  SchedulerStatus build() {
    final db = ref.watch(databaseProvider);
    final changes = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([..._sources(db), db.settings]),
        )
        .listen((_) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 500), sync);
        });
    final lifecycle = AppLifecycleListener(onResume: sync);
    ref.onDispose(() {
      _debounce?.cancel();
      unawaited(changes.cancel());
      lifecycle.dispose();
    });
    unawaited(Future.microtask(() => sync(force: true)));
    return const SchedulerStatus();
  }

  Future<void> sync({bool force = false}) async {
    SchedulerStatus next;
    try {
      next = await ref.read(notificationSchedulerProvider).sync(force: force);
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'reminders',
        ),
      );
      if (!ref.mounted) return;
      next = SchedulerStatus(
        access: state.access,
        scheduled: state.scheduled,
        error: 'Reminders could not be updated. Reopen the app to try again.',
      );
    }
    if (ref.mounted) state = next;
  }
}
