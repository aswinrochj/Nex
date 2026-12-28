import 'package:flutter/material.dart';

import '../../app/constants/layout.dart';
import 'detail_widgets.dart';

/// A search field above a row of filter chips.
class FilterBar extends StatelessWidget {
  const FilterBar({
    required this.hint,
    required this.query,
    required this.onQueryChanged,
    required this.chips,
    super.key,
  });

  final String hint;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          initialValue: query,
          onChanged: onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: Insets.xs),
        SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(spacing: Insets.sm, children: chips),
          ),
        ),
        const SizedBox(height: Insets.sm),
      ],
    );
  }
}

/// A chip that narrows a list to one of [values], or to all of them.
class ChoiceFilter<T extends Enum> extends StatelessWidget {
  const ChoiceFilter({
    required this.label,
    required this.values,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final List<T> values;
  final String Function(T) labelOf;
  final T? value;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = value;
    return FilterChip(
      label: Text(current == null ? label : labelOf(current)),
      selected: current != null,
      onSelected: (_) async {
        // Null cannot stand for "All", because it also means "dismissed".
        final choice = await chooseFrom<Object>(
          context,
          title: label,
          values: [_all, ...values],
          labelOf: (v) => v is T ? labelOf(v) : 'All',
          selected: current ?? _all,
        );
        if (choice != null) onChanged(choice is T ? choice : null);
      },
    );
  }

  static const _all = 'all';
}

class SortChip<T extends Enum> extends StatelessWidget {
  const SortChip({
    required this.values,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<T> values;
  final String Function(T) labelOf;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.sort),
      label: Text(labelOf(value)),
      tooltip: 'Sort by',
      onPressed: () async {
        final choice = await chooseFrom<T>(
          context,
          title: 'Sort by',
          values: values,
          labelOf: labelOf,
          selected: value,
        );
        if (choice != null) onChanged(choice);
      },
    );
  }
}
