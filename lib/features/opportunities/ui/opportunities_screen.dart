import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/filter_bar.dart';
import '../../../core/widgets/page_body.dart';
import '../domain/opportunity_enums.dart';
import '../domain/opportunity_views.dart';
import '../providers/opportunity_providers.dart';

TagTone toneOf(OpportunityStatus status) => switch (status) {
  OpportunityStatus.shortlisted ||
  OpportunityStatus.selected ||
  OpportunityStatus.winner => TagTone.positive,
  OpportunityStatus.registered ||
  OpportunityStatus.inProgress ||
  OpportunityStatus.submitted => TagTone.accent,
  _ => TagTone.neutral,
};

class OpportunitiesScreen extends ConsumerWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(opportunityFilterProvider);
    final update = ref.read(opportunityFilterProvider.notifier).update;
    void add() => context.push(Routes.newOpportunity());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Opportunities'),
        actions: [
          IconButton(
            tooltip: 'Smart Import',
            icon: const Icon(Icons.content_paste_go),
            onPressed: () => context.push(Routes.smartImport),
          ),
          IconButton(
            tooltip: 'Interviews',
            icon: const Icon(Icons.work_outline),
            onPressed: () => context.push(Routes.interviews),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        // The tabs stay alive, and hero tags must be unique among them.
        heroTag: null,
        onPressed: add,
        icon: const Icon(Icons.add),
        label: const Text('Add opportunity'),
      ),
      body: AsyncValueView(
        value: ref.watch(filteredOpportunitiesProvider),
        onRetry: () => ref.invalidate(opportunitiesProvider),
        builder: (items) {
          if (items.isEmpty && !filter.isNarrowed) {
            return const EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'No opportunities yet',
              message:
                  'Track hackathons, internships, competitions and '
                  'scholarships here.',
            );
          }
          return PageBody(
            children: [
              FilterBar(
                hint: 'Search opportunities',
                query: filter.query,
                onQueryChanged: (query) =>
                    update((f) => f.copyWith(query: query)),
                chips: [
                  ChoiceFilter(
                    label: 'Category',
                    values: OpportunityCategory.values,
                    labelOf: (c) => c.label,
                    value: filter.category,
                    onChanged: (c) =>
                        update((f) => f.copyWith(category: () => c)),
                  ),
                  ChoiceFilter(
                    label: 'Status',
                    values: OpportunityStatus.values,
                    labelOf: (s) => s.label,
                    value: filter.status,
                    onChanged: (s) =>
                        update((f) => f.copyWith(status: () => s)),
                  ),
                  SortChip(
                    values: OpportunitySort.values,
                    labelOf: (s) => s.label,
                    value: filter.sort,
                    onChanged: (s) => update((f) => f.copyWith(sort: s)),
                  ),
                ],
              ),
              if (items.isEmpty)
                const EmptyState(
                  icon: Icons.search_off,
                  title: 'No matches',
                  message: 'Try other words or filters.',
                ),
              for (final item in items) _OpportunityCard(item),
            ],
          );
        },
      ),
    );
  }
}

class _OpportunityCard extends ConsumerWidget {
  const _OpportunityCard(this.item);

  final OpportunityDetails item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final o = item.opportunity;
    final next = item.nextMilestone(today);

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Card(
        child: InkWell(
          onTap: () => context.push(
            Routes.record(RecordRef(RecordType.opportunity, o.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Insets.xs,
              children: [
                Text(o.name, style: theme.textTheme.titleMedium),
                if (o.organizer != null) Text(o.organizer!, style: muted),
                if (next != null)
                  Text(
                    '${next.title}: ${formatRelative(next.date, today)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                const SizedBox(height: Insets.xs),
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.xs,
                  children: [
                    Tag(o.status.label, tone: toneOf(o.status)),
                    Tag(o.category.label),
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
