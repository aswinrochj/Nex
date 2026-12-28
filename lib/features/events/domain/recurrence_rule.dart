import 'package:flutter/foundation.dart';

import '../../../core/domain/local_date.dart';
import 'event_enums.dart';

/// When an event happens. Occurrences are calculated, never stored.
@immutable
class RecurrenceRule {
  const RecurrenceRule({
    required this.start,
    this.recurrence = Recurrence.none,
    this.interval = 1,
    this.weekdays = 0,
    this.until,
    this.leapDayRule = LeapDayRule.feb28,
  }) : assert(interval > 0);

  final LocalDate start;
  final Recurrence recurrence;
  final int interval;

  /// Bit 0 is Monday. Zero means the weekday of [start]. Weekly only.
  final int weekdays;
  final LocalDate? until;
  final LeapDayRule leapDayRule;

  /// Occurrences from [from] to [to], both inclusive, in order.
  Iterable<LocalDate> between(LocalDate from, LocalDate to) sync* {
    final last = until != null && until! < to ? until! : to;
    for (final date in _from(from > start ? from : start)) {
      if (date > last) return;
      yield date;
    }
  }

  /// The first occurrence on or after [date], or null if there is none.
  LocalDate? nextOnOrAfter(LocalDate date) {
    for (final next in _from(date > start ? date : start)) {
      return until != null && next > until! ? null : next;
    }
    return null;
  }

  /// Occurrences on or after [from], which must not be before [start].
  Iterable<LocalDate> _from(LocalDate from) sync* {
    switch (recurrence) {
      case Recurrence.none:
        if (start >= from) yield start;
      case Recurrence.daily:
        yield* _step(start.daysUntil(from), (n) => start.addDays(n), from);
      case Recurrence.weekly:
        final firstWeek = start.startOfWeek;
        final mask = weekdays == 0 ? 1 << (start.weekday - 1) : weekdays;
        final weeks = firstWeek.daysUntil(from) ~/ 7;
        for (var n = weeks ~/ interval * interval; ; n += interval) {
          for (var day = 0; day < 7; day++) {
            if (mask & (1 << day) == 0) continue;
            final date = firstWeek.addDays(n * 7 + day);
            if (date >= from) yield date;
          }
        }
      case Recurrence.monthly:
        final months = (from.year - start.year) * 12 + from.month - start.month;
        yield* _step(months, start.addMonths, from);
      case Recurrence.yearly:
        yield* _step(from.year - start.year, _yearsLater, from);
    }
  }

  /// Yields `at(0)`, `at(interval)`, ... that are on or after [from], starting
  /// close to [elapsed] units so that old events cost nothing.
  Iterable<LocalDate> _step(
    int elapsed,
    LocalDate Function(int units) at,
    LocalDate from,
  ) sync* {
    for (var n = elapsed ~/ interval * interval; ; n += interval) {
      final date = at(n);
      if (date >= from) yield date;
    }
  }

  LocalDate _yearsLater(int years) {
    final year = start.year + years;
    final isLeapDay = start.month == 2 && start.day == 29;
    if (isLeapDay && LocalDate(year, 2, 1).daysInMonth == 28) {
      return leapDayRule == LeapDayRule.feb28
          ? LocalDate(year, 2, 28)
          : LocalDate(year, 3, 1);
    }
    return LocalDate(year, start.month, start.day);
  }
}
