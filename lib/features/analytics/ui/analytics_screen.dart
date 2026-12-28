import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/layout.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../data/analytics_repository.dart';
import '../domain/analytics.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  late var _year = ref.read(todayProvider).year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: AsyncValueView(
        value: ref.watch(analyticsProvider),
        onRetry: () => ref.invalidate(analyticsProvider),
        builder: (a) => a.isEmpty
            ? const EmptyState(
                icon: Icons.insights_outlined,
                title: 'No statistics yet',
                message: 'Statistics are calculated from the records you add.',
              )
            : _content(a),
      ),
    );
  }

  Widget _content(Analytics a) {
    final years = a.years(ref.watch(todayProvider).year);
    final year = years.contains(_year) ? _year : years.first;
    final results = a.roundResultsIn(year);

    return PageBody(
      children: [
        const SectionHeader('Opportunities'),
        _Numbers({
          'Added': a.total,
          'Active': a.active,
          'Registered': a.registered,
          'Submitted': a.submitted,
          'Shortlisted': a.shortlisted,
          'Selected': a.selected,
          'Won': a.winners,
          'Rejected': a.rejected,
          'Completed': a.completedOpportunities,
        }),
        const _Caption(
          'Registered to Won count every opportunity that got at least that '
          'far.',
        ),
        const SectionHeader('Success rates'),
        Card(
          child: Column(
            children: [
              _RateTile(
                'Shortlisting rate',
                a.shortlistingRate,
                'shortlisted or rejected',
              ),
              const Divider(),
              _RateTile(
                'Selection rate',
                a.selectionRate,
                'selected or rejected',
              ),
              const Divider(),
              _RateTile(
                'Winning rate',
                a.winningRate,
                'won, rejected or completed',
              ),
            ],
          ),
        ),
        const _Caption('Entries still waiting for a decision are not counted.'),
        const SectionHeader('Interviews'),
        _Numbers({
          'Applications': a.applications,
          'Scheduled': a.interviewsScheduled,
          'Attended': a.interviewsAttended,
          'Assessments done': a.assessmentsCompleted,
          'Selections': a.interviewSelections,
          'Rejections': a.interviewRejections,
        }),
        const SectionHeader('Activities'),
        _Numbers({'Upcoming': a.upcoming, 'Completed': a.completed}),
        const SectionHeader('Opportunities by category'),
        _Bars({
          for (final MapEntry(:key, :value) in a.byCategory.entries)
            key.label: value,
        }, empty: 'No opportunities yet.'),
        const SectionHeader('Participation by year'),
        _Bars({
          for (final MapEntry(:key, :value) in a.participationByYear.entries)
            '$key': value,
        }, empty: 'No registered opportunities yet.'),
        const SizedBox(height: Insets.lg),
        Wrap(
          spacing: Insets.sm,
          children: [
            for (final option in years)
              ChoiceChip(
                label: Text('$option'),
                selected: option == year,
                onSelected: (_) => setState(() => _year = option),
              ),
          ],
        ),
        SectionHeader('Participation by month, $year'),
        _MonthlyChart(
          series: [(name: 'Registered', values: a.participationIn(year))],
          empty: 'No registered opportunities in $year.',
        ),
        SectionHeader('Interview results by month, $year'),
        _MonthlyChart(
          series: [
            (name: 'Passed', values: [for (final r in results) r.passed]),
            (name: 'Not passed', values: [for (final r in results) r.failed]),
          ],
          empty: 'No interview results in $year.',
        ),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Insets.sm),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers(this.values);

  final Map<String, int> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: LayoutBuilder(
          builder: (context, constraints) => Wrap(
            runSpacing: Insets.md,
            children: [
              for (final MapEntry(key: label, :value) in values.entries)
                SizedBox(
                  width: constraints.maxWidth / 3,
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$value', style: theme.textTheme.headlineSmall),
                        Text(label, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RateTile extends StatelessWidget {
  const _RateTile(this.title, this.rate, this.denominator);

  final String title;
  final Rate rate;
  final String denominator;

  @override
  Widget build(BuildContext context) {
    final value = rate.value;
    return ListTile(
      title: Text(title),
      subtitle: Text(
        value == null
            ? 'None $denominator yet'
            : '${rate.count} of ${rate.outOf} $denominator',
      ),
      trailing: Text(
        value == null ? '–' : '${(value * 100).round()}%',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

/// Labelled horizontal bars, each with its value.
class _Bars extends StatelessWidget {
  const _Bars(this.values, {required this.empty});

  final Map<String, int> values;
  final String empty;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return Text(empty);
    final scheme = Theme.of(context).colorScheme;
    final most = values.values.reduce(math.max);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Column(
          spacing: Insets.sm,
          children: [
            for (final MapEntry(key: label, :value) in values.entries)
              MergeSemantics(
                child: Row(
                  spacing: Insets.sm,
                  children: [
                    Expanded(flex: 2, child: Text(label)),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: value / most,
                          child: Container(
                            height: 12,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 32,
                      child: Text('$value', textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

typedef _Series = ({String name, List<int> values});

/// Bars for the twelve months of a year, side by side for each series. Touch
/// a month to read its values.
class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.series, required this.empty});

  final List<_Series> series;
  final String empty;

  @override
  Widget build(BuildContext context) {
    final most = series.expand((s) => s.values).reduce(math.max);
    if (most == 0) return Text(empty);

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Checked for contrast and colour blindness against the card colour.
    final colors = theme.brightness == Brightness.light
        ? const [Color(0xFF6D3FD1), Color(0xFFD97706)]
        : const [Color(0xFF9574E8), Color(0xFFC9730C)];
    final step = math.max(1, (most / 4).ceil()).toDouble();
    final axis = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Insets.md,
          children: [
            if (series.length > 1)
              Wrap(
                spacing: Insets.md,
                children: [
                  for (final (index, s) in series.indexed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Insets.xs,
                      children: [
                        Container(width: 12, height: 12, color: colors[index]),
                        Text(s.name),
                      ],
                    ),
                ],
              ),
            Semantics(
              label: [
                for (var month = 0; month < 12; month++)
                  if (series.any((s) => s.values[month] > 0))
                    '${_months[month]}: ${[for (final s in series) '${s.name} ${s.values[month]}'].join(', ')}',
              ].join('. '),
              excludeSemantics: true,
              child: SizedBox(
                height: 180,
                child: BarChart(
                  duration: Duration.zero,
                  BarChartData(
                    maxY: (most / step).ceil() * step,
                    alignment: BarChartAlignment.spaceAround,
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: step,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: step,
                          getTitlesWidget: (value, _) =>
                              Text('${value.toInt()}', style: axis),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          getTitlesWidget: (value, _) => Padding(
                            padding: const EdgeInsets.only(top: Insets.xs),
                            child: Text(_months[value.toInt()][0], style: axis),
                          ),
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (_) => scheme.inverseSurface,
                        getTooltipItem: (group, _, rod, index) =>
                            BarTooltipItem(
                              '${_months[group.x]}\n'
                              '${series[index].name}: ${rod.toY.toInt()}',
                              TextStyle(color: scheme.onInverseSurface),
                            ),
                      ),
                    ),
                    barGroups: [
                      for (var month = 0; month < 12; month++)
                        BarChartGroupData(
                          x: month,
                          barsSpace: 2,
                          barRods: [
                            for (final (index, s) in series.indexed)
                              BarChartRodData(
                                toY: s.values[month].toDouble(),
                                color: colors[index],
                                width: series.length == 1 ? 12 : 7,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
