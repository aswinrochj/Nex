import 'package:flutter/foundation.dart';

/// A calendar date with no time zone: what the user means by "5 March".
@immutable
class LocalDate implements Comparable<LocalDate> {
  /// Normalises overflow the way [DateTime] does (32 January is 1 February).
  factory LocalDate(int year, int month, int day) =>
      LocalDate._(DateTime.utc(year, month, day));

  const LocalDate._(this._utc);

  factory LocalDate.of(DateTime local) =>
      LocalDate(local.year, local.month, local.day);

  /// Parses `YYYY-MM-DD`. Throws [FormatException] for anything else,
  /// including dates that do not exist.
  factory LocalDate.parse(String text) {
    if (!_pattern.hasMatch(text)) {
      throw FormatException('Not a date', text);
    }
    final parts = text.split('-').map(int.parse).toList();
    final date = LocalDate(parts[0], parts[1], parts[2]);
    if (date.toString() != text) {
      throw FormatException('No such date', text);
    }
    return date;
  }

  static final _pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  // UTC days are always 24 hours, so day arithmetic is safe across DST.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 is Monday, 7 is Sunday.
  int get weekday => _utc.weekday;

  LocalDate addDays(int days) => LocalDate(year, month, day + days);

  /// The same day [months] later, or the last day of a shorter month.
  LocalDate addMonths(int months) {
    final first = LocalDate(year, month + months, 1);
    return first.withDay(day);
  }

  /// This month's [value]th day, or its last day if the month is shorter.
  LocalDate withDay(int value) {
    final last = daysInMonth;
    return LocalDate(year, month, value > last ? last : value);
  }

  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;
  LocalDate get firstOfMonth => LocalDate(year, month, 1);
  LocalDate get startOfWeek => addDays(1 - weekday);

  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  /// Wall-clock [DateTime] on this date, for formatting and pickers.
  DateTime at([LocalTime? time]) =>
      DateTime(year, month, day, time?.hour ?? 0, time?.minute ?? 0);

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is LocalDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => '${'$year'.padLeft(4, '0')}-${_two(month)}-${_two(day)}';
}

/// A time of day with no date or time zone.
@immutable
class LocalTime implements Comparable<LocalTime> {
  const LocalTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24 && minute >= 0 && minute < 60);

  /// Parses `HH:mm`. Throws [FormatException] for anything else.
  factory LocalTime.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) throw FormatException('Not a time', text);
    return LocalTime(int.parse(match[1]!), int.parse(match[2]!));
  }

  static final _pattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

  final int hour;
  final int minute;

  @override
  int compareTo(LocalTime other) =>
      (hour * 60 + minute) - (other.hour * 60 + other.minute);

  @override
  bool operator ==(Object other) =>
      other is LocalTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => '${_two(hour)}:${_two(minute)}';
}

String _two(int value) => '$value'.padLeft(2, '0');
