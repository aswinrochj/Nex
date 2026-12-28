import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/formats.dart';
import '../domain/agenda_item.dart';

extension AgendaKindLook on AgendaKind {
  IconData get icon => switch (this) {
    AgendaKind.milestone => Icons.emoji_events_outlined,
    AgendaKind.interview => Icons.work_outline,
    AgendaKind.event => Icons.celebration_outlined,
    AgendaKind.deadline => Icons.flag_outlined,
  };

  Color color(Brightness brightness) => Color(switch ((this, brightness)) {
    (AgendaKind.milestone, Brightness.light) => 0xFF6D3FD1,
    (AgendaKind.milestone, Brightness.dark) => 0xFF9574E8,
    (AgendaKind.interview, Brightness.light) => 0xFF0891B2,
    (AgendaKind.interview, Brightness.dark) => 0xFF1D9BB8,
    (AgendaKind.event, Brightness.light) => 0xFFD97706,
    (AgendaKind.event, Brightness.dark) => 0xFFC9730C,
    (AgendaKind.deadline, Brightness.light) => 0xFFD6336C,
    (AgendaKind.deadline, Brightness.dark) => 0xFFE0558A,
  });
}

/// One agenda entry. Tapping it opens the record.
class AgendaTile extends StatelessWidget {
  const AgendaTile(this.item, {this.today, super.key});

  final AgendaItem item;

  /// Set to show the date too, relative to this day. Leave out where the date
  /// is already clear from the surroundings.
  final LocalDate? today;

  @override
  Widget build(BuildContext context) {
    final time = item.time == null
        ? null
        : [
            formatTime(item.time!),
            if (item.endTime != null) formatTime(item.endTime!),
          ].join(' – ');
    final when = [
      if (today != null) formatRelative(item.date, today!),
      ?time,
    ].join(', ');

    return ListTile(
      leading: Icon(
        item.kind.icon,
        color: item.kind.color(Theme.of(context).brightness),
      ),
      title: Text(
        item.title,
        style: item.isPending
            ? null
            : const TextStyle(decoration: TextDecoration.lineThrough),
      ),
      subtitle: Text(
        [
          item.context,
          if (when.isNotEmpty) when,
          if (item.isDone) 'Done',
          if (item.isCancelled) 'Cancelled',
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.record(item.opens)),
    );
  }
}

/// A card of agenda entries.
class AgendaCard extends StatelessWidget {
  const AgendaCard(this.items, {this.today, super.key});

  final List<AgendaItem> items;
  final LocalDate? today;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const Divider(),
            AgendaTile(item, today: today),
          ],
        ],
      ),
    );
  }
}
