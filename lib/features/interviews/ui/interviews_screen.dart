import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_bar.dart';
import '../../../core/widgets/page_body.dart';
import '../data/interview_repository.dart';
import '../domain/interview_enums.dart';
import '../domain/interview_views.dart';

TagTone interviewTone(InterviewStatus status) => switch (status) {
  InterviewStatus.selected => TagTone.positive,
  InterviewStatus.rejected || InterviewStatus.onHold => TagTone.neutral,
  _ => TagTone.accent,
};

enum InterviewSort {
  nextRound('Next round'),
  dateAdded('Date added'),
  company('Company'),
  status('Status');

  const InterviewSort(this.label);
  final String label;
}

/// Sorts for display. [items] arrive newest first.
List<InterviewDetails> sortInterviews(
  Iterable<InterviewDetails> items,
  InterviewSort sort,
  LocalDate today,
) {
  final far = LocalDate(9999, 12, 31);
  int compare(InterviewDetails a, InterviewDetails b) => switch (sort) {
    InterviewSort.nextRound => (a.nextRound(today)?.date ?? far).compareTo(
      b.nextRound(today)?.date ?? far,
    ),
    InterviewSort.dateAdded => b.interview.createdAt.compareTo(
      a.interview.createdAt,
    ),
    InterviewSort.company => a.interview.company.toLowerCase().compareTo(
      b.interview.company.toLowerCase(),
    ),
    InterviewSort.status => a.interview.status.index.compareTo(
      b.interview.status.index,
    ),
  };
  return items.toList()..sort(compare);
}

class InterviewsScreen extends ConsumerStatefulWidget {
  const InterviewsScreen({super.key});

  @override
  ConsumerState<InterviewsScreen> createState() => _InterviewsScreenState();
}

class _InterviewsScreenState extends ConsumerState<InterviewsScreen> {
  var _query = '';
  var _sort = InterviewSort.nextRound;
  InterviewStatus? _status;

  bool _matches(InterviewDetails item) {
    final needle = _query.trim().toLowerCase();
    final i = item.interview;
    return (_status == null || i.status == _status) &&
        '${i.company}\n${i.jobTitle}'.toLowerCase().contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Interviews')),
      floatingActionButton: FloatingActionButton.extended(
        // The tabs stay alive, and hero tags must be unique among them.
        heroTag: null,
        onPressed: () => context.push(Routes.newInterview),
        icon: const Icon(Icons.add),
        label: const Text('Add interview'),
      ),
      body: AsyncValueView(
        value: ref.watch(interviewsProvider),
        onRetry: () => ref.invalidate(interviewsProvider),
        builder: (interviews) {
          if (interviews.isEmpty) {
            return const EmptyState(
              icon: Icons.work_outline,
              title: 'No interviews yet',
              message:
                  'Track applications, interview rounds and preparation notes '
                  'here.',
            );
          }
          final shown = sortInterviews(
            interviews.where(_matches),
            _sort,
            today,
          );
          return PageBody(
            children: [
              FilterBar(
                hint: 'Search companies and roles',
                query: _query,
                onQueryChanged: (query) => setState(() => _query = query),
                chips: [
                  ChoiceFilter(
                    label: 'Status',
                    values: InterviewStatus.values,
                    labelOf: (s) => s.label,
                    value: _status,
                    onChanged: (s) => setState(() => _status = s),
                  ),
                  SortChip(
                    values: InterviewSort.values,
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
              for (final item in shown) _InterviewCard(item, today),
            ],
          );
        },
      ),
    );
  }
}

class _InterviewCard extends StatelessWidget {
  const _InterviewCard(this.item, this.today);

  final InterviewDetails item;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final i = item.interview;
    final next = item.nextRound(today);

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Card(
        child: InkWell(
          onTap: () => context.push(
            Routes.record(RecordRef(RecordType.interview, i.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Insets.xs,
              children: [
                Text(i.company, style: theme.textTheme.titleMedium),
                Text(
                  i.jobTitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (next != null)
                  Text(
                    '${next.title}: ${formatRelative(next.date, today)}'
                    '${next.time == null ? '' : ', ${formatTime(next.time!)}'}',
                  ),
                const SizedBox(height: Insets.xs),
                Wrap(
                  spacing: Insets.sm,
                  children: [
                    Tag(i.status.label, tone: interviewTone(i.status)),
                    Tag(i.jobType.label),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
