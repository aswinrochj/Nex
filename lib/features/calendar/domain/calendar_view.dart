import '../../../core/domain/local_date.dart';
import '../../agenda/data/agenda_repository.dart';

enum CalendarMode {
  month('Month'),
  week('Week'),
  day('Day');

  const CalendarMode(this.label);
  final String label;

  /// The dates on screen when [focus] is selected. A month shows whole weeks.
  DateRange range(LocalDate focus) {
    switch (this) {
      case CalendarMode.month:
        final first = focus.firstOfMonth;
        final last = first.withDay(31);
        return (from: first.startOfWeek, to: last.startOfWeek.addDays(6));
      case CalendarMode.week:
        return (from: focus.startOfWeek, to: focus.startOfWeek.addDays(6));
      case CalendarMode.day:
        return (from: focus, to: focus);
    }
  }

  LocalDate move(LocalDate focus, int steps) => switch (this) {
    CalendarMode.month => focus.addMonths(steps),
    CalendarMode.week => focus.addDays(7 * steps),
    CalendarMode.day => focus.addDays(steps),
  };
}
