import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../data/event_repository.dart';
import 'event_enums.dart';

extension RepeatingAlert on Event {
  /// Whether this belongs in the list of daily and weekly alerts.
  bool get isDailyOrWeekly =>
      recurrence == Recurrence.daily || recurrence == Recurrence.weekly;

  /// The next date whose start is still ahead, or null if there is none.
  LocalDate? nextAfter(DateTime now) {
    final today = LocalDate.of(now);
    final next = rule.nextOnOrAfter(today);
    final hasStarted =
        next == today && startTime != null && !today.at(startTime).isAfter(now);
    return hasStarted ? rule.nextOnOrAfter(today.addDays(1)) : next;
  }
}

/// The first day on or after [today] that is in [weekdays], a bit mask with
/// Monday as bit 0. Zero stands for every day.
LocalDate firstAlertDay(LocalDate today, int weekdays) {
  var day = today;
  while (weekdays != 0 && weekdays & (1 << (day.weekday - 1)) == 0) {
    day = day.addDays(1);
  }
  return day;
}
