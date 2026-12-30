import 'package:flutter/material.dart';

/// The shown period, with arrows to the ones before and after it.
class PeriodBar extends StatelessWidget {
  const PeriodBar({
    required this.title,
    required this.unit,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final String title;

  /// "month" or "year".
  final String unit;

  /// Null where there is nothing further.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Previous $unit',
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: 'Next $unit',
          icon: const Icon(Icons.chevron_right),
          onPressed: onNext,
        ),
      ],
    );
  }
}
