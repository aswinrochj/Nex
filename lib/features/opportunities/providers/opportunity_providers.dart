import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utilities/clock.dart';
import '../data/opportunity_repository.dart';
import '../domain/opportunity_views.dart';

final opportunitiesProvider =
    StreamProvider.autoDispose<List<OpportunityDetails>>(
      (ref) => ref.watch(opportunityRepositoryProvider).watchAll(),
    );

final opportunityProvider = StreamProvider.autoDispose
    .family<OpportunityDetails?, String>(
      (ref, id) => ref.watch(opportunityRepositoryProvider).watch(id),
    );

final opportunityFilterProvider =
    NotifierProvider<OpportunityFilterNotifier, OpportunityFilter>(
      OpportunityFilterNotifier.new,
    );

class OpportunityFilterNotifier extends Notifier<OpportunityFilter> {
  @override
  OpportunityFilter build() => const OpportunityFilter();

  void update(OpportunityFilter Function(OpportunityFilter) change) =>
      state = change(state);
}

final filteredOpportunitiesProvider =
    Provider.autoDispose<AsyncValue<List<OpportunityDetails>>>((ref) {
      final filter = ref.watch(opportunityFilterProvider);
      final today = ref.watch(todayProvider);
      return ref
          .watch(opportunitiesProvider)
          .whenData((items) => filter.apply(items, today));
    });
