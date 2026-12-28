import '../../../core/database/app_database.dart';
import '../../../core/utilities/formats.dart';
import 'event_enums.dart';

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Describes how [event] repeats, such as "Every 2 weeks on Mon, Fri".
String describeRecurrence(Event event) {
  if (event.recurrence == Recurrence.none) return event.recurrence.label;
  final every = event.recurrenceInterval == 1
      ? event.recurrence.label
      : 'Every ${event.recurrenceInterval} ${event.recurrence.unit}s';
  final days = [
    for (final (index, name) in weekdayNames.indexed)
      if (event.recurrenceWeekdays & (1 << index) != 0) name,
  ];
  return [
    every,
    if (event.recurrence == Recurrence.weekly && days.isNotEmpty)
      'on ${days.join(', ')}',
    if (event.recurrenceUntil != null)
      'until ${formatDate(event.recurrenceUntil!)}',
  ].join(' ');
}
