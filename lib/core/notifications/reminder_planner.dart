import 'package:flutter/foundation.dart';

import '../../app/routes.dart';
import '../../features/agenda/domain/agenda_item.dart';
import '../../features/reminders/domain/reminder_spec.dart';
import '../domain/local_date.dart';
import '../domain/record_ref.dart';
import '../utilities/formats.dart';

/// Identifies one delivery: a reminder, for one occurrence of its record.
typedef DeliveryKey = ({String reminderId, LocalDate occurrence});

typedef OwnedReminder = ({String id, RecordRef owner, ReminderSpec spec});

@immutable
class PlannedNotification {
  const PlannedNotification({
    required this.key,
    required this.fireAt,
    required this.title,
    required this.body,
    required this.payload,
    required this.spec,
  });

  final DeliveryKey key;

  /// Wall-clock time.
  final DateTime fireAt;
  final String title;
  final String body;
  final String payload;

  /// The rule that led to this notification.
  final ReminderSpec spec;

  /// Worth an exact alarm: the user asked for a precise moment.
  bool get exact => spec.kind != ReminderKind.daysBefore;
}

/// Works out which notifications should exist. [items] may be in any order and
/// contain several occurrences of a recurring event. [subjects] describes the
/// owners of custom reminders, which fire at a moment of their own.
///
/// Includes notifications that are already due, so that the caller can tell a
/// late delivery from one that is no longer wanted.
List<PlannedNotification> planNotifications({
  required Iterable<AgendaItem> items,
  required Map<RecordRef, ReminderSubject> subjects,
  required Iterable<OwnedReminder> reminders,
  required bool hideDetails,
}) {
  final planned = <DeliveryKey, PlannedNotification>{};
  void plan(
    OwnedReminder reminder, {
    required LocalDate occurrence,
    required DateTime fireAt,
    required ReminderSubject about,
  }) {
    final key = (reminderId: reminder.id, occurrence: occurrence);
    final message = reminder.spec.message;
    planned.putIfAbsent(
      key,
      () => PlannedNotification(
        key: key,
        fireAt: fireAt,
        title: hideDetails ? 'Reminder' : message ?? about.title,
        body: hideDetails
            ? 'Open the app to see the details.'
            : [
                if (message != null) about.title,
                about.context,
                ..._when(about, LocalDate.of(fireAt)),
              ].join(' · '),
        payload: about.opens.toString(),
        spec: reminder.spec,
      ),
    );
  }

  final relative = <RecordRef, List<OwnedReminder>>{};
  for (final reminder in reminders) {
    if (!reminder.spec.isCustom) {
      relative.putIfAbsent(reminder.owner, () => []).add(reminder);
      continue;
    }
    final about = subjects[reminder.owner];
    if (about == null || !about.isActive) continue;
    // A fixed moment fires once, however often an event repeats.
    final date = reminder.spec.date!;
    plan(
      reminder,
      occurrence: date,
      fireAt: date.at(reminder.spec.time),
      about: about,
    );
  }
  for (final item in items.where((item) => item.isPending)) {
    for (final reminder in relative[item.ref] ?? const <OwnedReminder>[]) {
      final fireAt = reminder.spec.fireAt(item.date, item.time);
      if (fireAt == null) continue;
      plan(
        reminder,
        occurrence: item.date,
        fireAt: fireAt,
        about: ReminderSubject(
          title: item.title,
          context: item.context,
          opens: item.opens,
          date: item.date,
          time: item.time,
        ),
      );
    }
  }
  return planned.values.toList()..sort((a, b) => a.fireAt.compareTo(b.fireAt));
}

/// Asks for the bank balance at the start of this month and of the next ones,
/// except where the user has [answered] already.
List<PlannedNotification> planBalanceQuestions({
  required LocalDate today,
  required Set<LocalDate> answered,
  required bool hideDetails,
}) {
  const spec = ReminderSpec.daysBefore(0, LocalTime(9, 0));
  return [
    for (var i = 0; i <= 6; i++)
      if (today.firstOfMonth.addMonths(i) case final month
          when !answered.contains(month))
        PlannedNotification(
          key: (reminderId: 'money.balance', occurrence: month),
          fireAt: spec.fireAt(month, null)!,
          title: hideDetails ? 'Reminder' : 'What is your bank balance?',
          body: hideDetails
              ? 'Open the app to see the details.'
              : 'A new month has started. Enter your balance to keep track of '
                    'your money.',
          payload: Routes.money,
          spec: spec,
        ),
  ];
}

List<String> _when(ReminderSubject about, LocalDate seenOn) {
  final on = about.date;
  if (on == null) return const [];
  final relative = formatRelative(on, seenOn);
  final date = formatDate(on);
  return [
    relative == date ? date : '$relative, $date',
    if (about.time != null) formatTime(about.time!),
  ];
}
