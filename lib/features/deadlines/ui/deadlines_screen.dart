import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_bar.dart';
import '../../../core/widgets/page_body.dart';
import '../data/deadline_repository.dart';
import '../domain/deadline_enums.dart';

enum DeadlineSort {
  date('Deadline'),
  priority('Priority'),
  status('Status'),
  title('Title'),
  dateAdded('Date added');

  const DeadlineSort(this.label);
  final String label;
}

/// Sorts for display. Finished deadlines always come after open ones.
List<Deadline> sortDeadlines(Iterable<Deadline> items, DeadlineSort sort) {
  int compare(Deadline a, Deadline b) => switch (sort) {
    DeadlineSort.date => 0,
    DeadlineSort.priority => b.priority.index.compareTo(a.priority.index),
    DeadlineSort.status => a.status.index.compareTo(b.status.index),
    DeadlineSort.title => a.title.toLowerCase().compareTo(
      b.title.toLowerCase(),
    ),
    DeadlineSort.dateAdded => b.createdAt.compareTo(a.createdAt),
  };
  return items.toList()..sort((a, b) {
    if (a.status.isOpen != b.status.isOpen) return a.status.isOpen ? -1 : 1;
    final order = compare(a, b);
    return order != 0 ? order : a.date.compareTo(b.date);
  });
}

class DeadlinesScreen extends ConsumerStatefulWidget {
  const DeadlinesScreen({super.key});

  @override
  ConsumerState<DeadlinesScreen> createState() => _DeadlinesScreenState();
}

class _DeadlinesScreenState extends ConsumerState<DeadlinesScreen> {
  var _query = '';
  var _sort = DeadlineSort.date;
  DeadlineCategory? _category;
  Priority? _priority;
  DeadlineStatus? _status;

  bool _matches(Deadline d) =>
      (_category == null || d.category == _category) &&
      (_priority == null || d.priority == _priority) &&
      (_status == null || d.status == _status) &&
      d.title.toLowerCase().contains(_query.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deadlines')),
      floatingActionButton: FloatingActionButton.extended(
        // The tabs stay alive, and hero tags must be unique among them.
        heroTag: null,
        onPressed: () => context.push(Routes.newDeadline),
        icon: const Icon(Icons.add),
        label: const Text('Add deadline'),
      ),
      body: AsyncValueView(
        value: ref.watch(deadlinesProvider),
        onRetry: () => ref.invalidate(deadlinesProvider),
        builder: (deadlines) {
          if (deadlines.isEmpty) {
            return const EmptyState(
              icon: Icons.flag_outlined,
              title: 'No deadlines yet',
              message:
                  'Track assignments, exams, renewals and personal tasks here.',
            );
          }
          final shown = sortDeadlines(deadlines.where(_matches), _sort);
          return PageBody(
            children: [
              FilterBar(
                hint: 'Search deadlines',
                query: _query,
                onQueryChanged: (query) => setState(() => _query = query),
                chips: [
                  ChoiceFilter(
                    label: 'Category',
                    values: DeadlineCategory.values,
                    labelOf: (c) => c.label,
                    value: _category,
                    onChanged: (c) => setState(() => _category = c),
                  ),
                  ChoiceFilter(
                    label: 'Priority',
                    values: Priority.values,
                    labelOf: (p) => p.label,
                    value: _priority,
                    onChanged: (p) => setState(() => _priority = p),
                  ),
                  ChoiceFilter(
                    label: 'Status',
                    values: DeadlineStatus.values,
                    labelOf: (s) => s.label,
                    value: _status,
                    onChanged: (s) => setState(() => _status = s),
                  ),
                  SortChip(
                    values: DeadlineSort.values,
                    labelOf: (s) => s.label,
                    value: _sort,
                    onChanged: (s) => setState(() => _sort = s),
                  ),
                ],
              ),
              if (shown.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  title: 'No matches',
                  message: 'Try other words or filters.',
                ),
              for (final deadline in shown) _DeadlineCard(deadline),
            ],
          );
        },
      ),
    );
  }
}

class _DeadlineCard extends ConsumerWidget {
  const _DeadlineCard(this.deadline);

  final Deadline deadline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final isDone = deadline.status == DeadlineStatus.completed;
    final isOverdue = deadline.status.isOpen && deadline.date < today;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Card(
        child: ListTile(
          leading: Checkbox(
            value: isDone,
            semanticLabel: '${deadline.title} completed',
            onChanged: (_) => ref
                .read(deadlineRepositoryProvider)
                .setStatus(
                  deadline.id,
                  isDone ? DeadlineStatus.pending : DeadlineStatus.completed,
                ),
          ),
          title: Text(
            deadline.title,
            style: isDone
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          subtitle: Text(
            '${formatDateTime(deadline.date, deadline.time)}'
            '${isOverdue ? ' · Overdue' : ''}',
          ),
          trailing: PriorityTag(deadline.priority),
          onTap: () => context.push(
            Routes.record(RecordRef(RecordType.deadline, deadline.id)),
          ),
        ),
      ),
    );
  }
}

class PriorityTag extends StatelessWidget {
  const PriorityTag(this.priority, {super.key});

  final Priority priority;

  @override
  Widget build(BuildContext context) => Tag(
    priority.label,
    tone: switch (priority) {
      Priority.low || Priority.medium => TagTone.neutral,
      Priority.high => TagTone.accent,
      Priority.critical => TagTone.warning,
    },
  );
}
