import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/constants/layout.dart';
import '../domain/money_category.dart';
import '../domain/money_report.dart';

/// Fixed for each category, so a colour always means the same thing.
Color categoryColor(MoneyCategory category, Brightness brightness) {
  final (light, dark) = switch (category) {
    MoneyCategory.food || MoneyCategory.salary => (0xFF2A78D6, 0xFF3987E5),
    MoneyCategory.travel || MoneyCategory.family => (0xFF1BAF7A, 0xFF199E70),
    MoneyCategory.bills || MoneyCategory.prize => (0xFFEDA100, 0xFFC98500),
    MoneyCategory.shopping => (0xFF008300, 0xFF008300),
    MoneyCategory.education || MoneyCategory.refund => (0xFF4A3AA7, 0xFF9085E9),
    MoneyCategory.health => (0xFFE34948, 0xFFE66767),
    MoneyCategory.entertainment => (0xFFE87BA4, 0xFFD55181),
    MoneyCategory.savings => (0xFFEB6834, 0xFFD95926),
    MoneyCategory.otherSpent ||
    MoneyCategory.otherReceived => (0xFF8A8894, 0xFF8F8D99),
  };
  return Color(brightness == Brightness.light ? light : dark);
}

/// A pie chart of [parts], with the same categories listed below it. Slices
/// carry their icon and share, so the colours are not needed to read it.
class CategoryPie extends StatelessWidget {
  const CategoryPie({
    required this.parts,
    required this.total,
    required this.format,
    super.key,
  });

  /// Largest first.
  final List<({MoneyCategory category, int amount})> parts;
  final int total;
  final String Function(int) format;

  /// Slices below this share have no room for a label.
  static const _labelled = 0.07;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Insets.md,
      children: [
        // The list below says the same in words.
        ExcludeSemantics(
          child: Center(
            child: SizedBox.square(
              dimension: 240,
              child: MediaQuery.withNoTextScaling(
                child: PieChart(
                  duration: Duration.zero,
                  PieChartData(
                    startDegreeOffset: -90,
                    centerSpaceRadius: 0,
                    sectionsSpace: parts.length > 1 ? 2 : 0,
                    pieTouchData: PieTouchData(enabled: false),
                    sections: [for (final part in parts) _section(part, theme)],
                  ),
                ),
              ),
            ),
          ),
        ),
        for (final (:category, :amount) in parts)
          MergeSemantics(
            child: Row(
              spacing: Insets.sm,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: categoryColor(category, theme.brightness),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Icon(category.icon, size: 20, color: scheme.onSurfaceVariant),
                Expanded(child: Text(category.label)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(format(amount), style: theme.textTheme.titleSmall),
                    Text(
                      formatShare(amount, total),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  PieChartSectionData _section(
    ({MoneyCategory category, int amount}) part,
    ThemeData theme,
  ) {
    final color = categoryColor(part.category, theme.brightness);
    // Whichever of the two has more contrast with the slice.
    final ink = color.computeLuminance() > 0.179 ? Colors.black : Colors.white;
    return PieChartSectionData(
      value: part.amount.toDouble(),
      color: color,
      radius: 118,
      showTitle: false,
      badgePositionPercentageOffset: parts.length == 1 ? 0 : 0.68,
      badgeWidget: part.amount / total < _labelled
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(part.category.icon, size: 18, color: ink),
                Text(
                  formatShare(part.amount, total),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}
