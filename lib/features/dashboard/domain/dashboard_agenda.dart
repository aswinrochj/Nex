import '../../../core/domain/local_date.dart';
import '../../agenda/domain/agenda_item.dart';

/// Sorts the agenda into dashboard sections. Every item appears in the first
/// section that fits it, and only there.
class DashboardAgenda {
  factory DashboardAgenda.from(List<AgendaItem> items, DateTime now) {
    final today = LocalDate.of(now);
    final time = LocalTime(now.hour, now.minute);
    final pending = items.where((item) => item.isPending).toList()
      ..sort(AgendaItem.compare);

    bool isOver(AgendaItem item) =>
        item.date < today ||
        (item.date == today &&
            item.time != null &&
            (item.endTime ?? item.time!).compareTo(time) < 0);

    // An event that has passed needs nothing more; a deadline still does.
    final overdue = pending
        .where((item) => item.date < today && item.isDeadline)
        .toList();
    final ahead = pending.where((item) => !isOver(item)).toList();
    final next = ahead.firstOrNull;

    final placed = <AgendaItem>{?next};
    List<AgendaItem> take(bool Function(AgendaItem) test, {int? limit}) {
      final matches = ahead.where((i) => !placed.contains(i) && test(i));
      final taken = (limit == null ? matches : matches.take(limit)).toList();
      placed.addAll(taken);
      return taken;
    }

    final soon = today.addDays(30);
    final todayItems = take((i) => i.date == today);
    final interview = next?.kind == AgendaKind.interview
        ? null
        : take((i) => i.kind == AgendaKind.interview, limit: 1).firstOrNull;
    final deadlines = take((i) => i.isDeadline && i.date <= soon, limit: 3);
    final announcements = take(
      (i) => i.isAnnouncement && i.date <= soon,
      limit: 3,
    );
    // Only the next date of a recurring event, so a daily one cannot fill it.
    final seen = <Object>{for (final item in placed) item.ref};
    final comingUp = take((i) => i.date <= soon && seen.add(i.ref), limit: 5);

    final done = items.where((item) => item.isDone).toList()
      ..sort((a, b) => AgendaItem.compare(b, a));

    return DashboardAgenda._(
      next: next,
      overdue: overdue,
      today: todayItems,
      nextInterview: interview,
      deadlines: deadlines,
      announcements: announcements,
      comingUp: comingUp,
      recentlyCompleted: done.take(3).toList(),
      deadlinesThisWeek: ahead
          .where((i) => i.isDeadline && i.date <= today.addDays(7))
          .length,
    );
  }

  const DashboardAgenda._({
    required this.next,
    required this.overdue,
    required this.today,
    required this.nextInterview,
    required this.deadlines,
    required this.announcements,
    required this.comingUp,
    required this.recentlyCompleted,
    required this.deadlinesThisWeek,
  });

  final AgendaItem? next;
  final List<AgendaItem> overdue;
  final List<AgendaItem> today;
  final AgendaItem? nextInterview;
  final List<AgendaItem> deadlines;
  final List<AgendaItem> announcements;
  final List<AgendaItem> comingUp;
  final List<AgendaItem> recentlyCompleted;
  final int deadlinesThisWeek;
}
