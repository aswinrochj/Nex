import 'package:flutter/foundation.dart';

import '../../../core/domain/local_date.dart';
import '../../../core/utilities/formats.dart';

enum ReminderKind { daysBefore, minutesBefore, absolute }

/// When to remind the user, relative to a record or at a fixed moment.
@immutable
class ReminderSpec {
  const ReminderSpec.daysBefore(int this.amount, LocalTime this.time)
    : kind = ReminderKind.daysBefore,
      date = null,
      message = null;

  /// Only fires for records that have a time.
  const ReminderSpec.minutesBefore(int this.amount)
    : kind = ReminderKind.minutesBefore,
      date = null,
      time = null,
      message = null;

  /// A custom reminder. It does not depend on the date of its record.
  const ReminderSpec.absolute(
    LocalDate this.date,
    LocalTime this.time, {
    this.message,
  }) : kind = ReminderKind.absolute,
       amount = null;

  factory ReminderSpec.fromJson(Map<String, dynamic> json) =>
      switch (json['kind']) {
        'daysBefore' => ReminderSpec.daysBefore(
          json['amount'] as int,
          LocalTime.parse(json['time'] as String),
        ),
        'minutesBefore' => ReminderSpec.minutesBefore(json['amount'] as int),
        final other => throw FormatException('Unknown reminder', other),
      };

  final ReminderKind kind;
  final int? amount;
  final LocalDate? date;
  final LocalTime? time;

  /// The user's own words, for a custom reminder.
  final String? message;

  bool get isCustom => kind == ReminderKind.absolute;

  /// Only relative reminders can be defaults, so only those are serialised.
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'amount': amount,
    if (time != null) 'time': '$time',
  };

  /// Wall-clock moment of the reminder for a record on [on] at [at], or null
  /// if it cannot apply.
  DateTime? fireAt(LocalDate on, LocalTime? at) => switch (kind) {
    ReminderKind.daysBefore => on.addDays(-amount!).at(time),
    ReminderKind.absolute => date!.at(time),
    ReminderKind.minutesBefore when at == null => null,
    // Built from fields, not by subtracting a Duration, so that the result is
    // the wall-clock time the user expects when clocks change in between.
    ReminderKind.minutesBefore => DateTime(
      on.year,
      on.month,
      on.day,
      at!.hour,
      at.minute - amount!,
    ),
  };

  String get label => switch (kind) {
    ReminderKind.daysBefore when amount == 0 =>
      'On the day at ${formatTime(time!)}',
    ReminderKind.daysBefore =>
      '${plural(amount!, 'day')} before at ${formatTime(time!)}',
    ReminderKind.minutesBefore when amount == 0 => 'At the start time',
    ReminderKind.minutesBefore when amount! % 60 == 0 =>
      '${plural(amount! ~/ 60, 'hour')} before',
    ReminderKind.minutesBefore => '${plural(amount!, 'minute')} before',
    ReminderKind.absolute => [
      ?message,
      formatDateTime(date!, time),
    ].join(' · '),
  };

  @override
  bool operator ==(Object other) =>
      other is ReminderSpec &&
      other.kind == kind &&
      other.amount == amount &&
      other.date == date &&
      other.time == time &&
      other.message == message;

  @override
  int get hashCode => Object.hash(kind, amount, date, time, message);
}
