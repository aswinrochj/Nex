import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_bar.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../data/event_repository.dart';
import '../domain/event_enums.dart';

IconData iconOf(EventCategory category) => switch (category) {
  EventCategory.birthday => Icons.cake_outlined,
  EventCategory.anniversary => Icons.favorite_outline,
  EventCategory.festival => Icons.festival_outlined,
  EventCategory.college => Icons.school_outlined,
  EventCategory.personal => Icons.person_outline,
  EventCategory.meeting => Icons.groups_outlined,
  EventCategory.celebration => Icons.celebration_outlined,
  EventCategory.contest => Icons.emoji_events_outlined,
  EventCategory.custom => Icons.event_outlined,
};

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  var _query = '';
  EventCategory? _category;

  bool _matches(Event event) {
    if (_category != null && event.category != _category) return false;
    final needle = _query.trim().toLowerCase();
    return needle.isEmpty ||
        [
          event.name,
          event.personOrOrganizer,
          event.location,
        ].any((text) => text?.toLowerCase().contains(needle) ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      floatingActionButton: FloatingActionButton.extended(
        // The tabs stay alive, and hero tags must be unique among them.
        heroTag: null,
        onPressed: () => context.push(Routes.newEvent()),
        icon: const Icon(Icons.add),
        label: const Text('Add event'),
      ),
      body: AsyncValueView(
        value: ref.watch(eventsProvider),
        onRetry: () => ref.invalidate(eventsProvider),
        builder: (events) {
          if (events.isEmpty) {
            return const EmptyState(
              icon: Icons.celebration_outlined,
              title: 'No events yet',
              message:
                  'Keep birthdays, anniversaries, meetings and college events '
                  'here.',
            );
          }
          final upcoming = <(Event, LocalDate)>[];
          final past = <Event>[];
          for (final event in events.where(_matches)) {
            final next = event.rule.nextOnOrAfter(today);
            next == null ? past.add(event) : upcoming.add((event, next));
          }
          upcoming.sort((a, b) => a.$2.compareTo(b.$2));
          past.sort((a, b) => b.date.compareTo(a.date));

          return PageBody(
            children: [
              FilterBar(
                hint: 'Search events and people',
                query: _query,
                onQueryChanged: (query) => setState(() => _query = query),
                chips: [
                  ChoiceFilter(
                    label: 'Category',
                    values: EventCategory.values,
                    labelOf: (c) => c.label,
                    value: _category,
                    onChanged: (c) => setState(() => _category = c),
                  ),
                ],
              ),
              if (upcoming.isEmpty && past.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  title: 'No matches',
                  message: 'Try other words or filters.',
                ),
              for (final (event, next) in upcoming)
                _EventCard(event: event, date: next, today: today),
              if (past.isNotEmpty) const SectionHeader('Past'),
              for (final event in past)
                _EventCard(event: event, date: event.date, today: today),
            ],
          );
        },
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.date,
    required this.today,
  });

  final Event event;
  final LocalDate date;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Card(
        child: ListTile(
          leading: Icon(iconOf(event.category)),
          title: Text(event.name),
          subtitle: Text(formatDateTime(date, event.startTime)),
          trailing: Text(formatRelative(date, today)),
          onTap: () => context.push(
            Routes.record(RecordRef(RecordType.event, event.id)),
          ),
        ),
      ),
    );
  }
}
