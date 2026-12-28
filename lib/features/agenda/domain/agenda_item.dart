import 'package:flutter/foundation.dart';

import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';

enum AgendaKind {
  milestone('Milestones'),
  interview('Interviews'),
  event('Events'),
  deadline('Deadlines');

  const AgendaKind(this.label);
  final String label;
}

/// What a custom reminder is about. Unlike an [AgendaItem] it needs no date, so
/// an opportunity or application as a whole can have one.
@immutable
class ReminderSubject {
  const ReminderSubject({
    required this.title,
    required this.context,
    required this.opens,
    this.isActive = true,
    this.date,
    this.time,
  });

  ReminderSubject.of(AgendaItem item)
    : title = item.title,
      context = item.context,
      opens = item.opens,
      isActive = item.isPending,
      date = item.isRecurring ? null : item.date,
      time = item.isRecurring ? null : item.time;

  final String title;
  final String context;
  final RecordRef opens;

  /// False once the record is done or abandoned, which silences its reminders.
  final bool isActive;
  final LocalDate? date;
  final LocalTime? time;
}

/// One dated entry from any feature. The dashboard, the calendar and the
/// notification scheduler all read these, so they always agree.
@immutable
class AgendaItem {
  const AgendaItem({
    required this.ref,
    required this.opens,
    required this.kind,
    required this.title,
    required this.context,
    required this.date,
    this.time,
    this.endTime,
    this.isDeadline = false,
    this.isAnnouncement = false,
    this.isDone = false,
    this.isCancelled = false,
    this.isRecurring = false,
  });

  /// The dated record itself, which owns the reminders.
  final RecordRef ref;

  /// The record whose screen shows this item.
  final RecordRef opens;
  final AgendaKind kind;
  final String title;

  /// What the item belongs to, such as an opportunity name or a category.
  final String context;
  final LocalDate date;
  final LocalTime? time;
  final LocalTime? endTime;
  final bool isDeadline;
  final bool isAnnouncement;
  final bool isDone;
  final bool isCancelled;
  final bool isRecurring;

  bool get isPending => !isDone && !isCancelled;

  /// Date order, with all-day items before timed ones.
  static int compare(AgendaItem a, AgendaItem b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    if (a.time == null || b.time == null) {
      if (a.time != b.time) return a.time == null ? -1 : 1;
    } else {
      final byTime = a.time!.compareTo(b.time!);
      if (byTime != 0) return byTime;
    }
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }
}
