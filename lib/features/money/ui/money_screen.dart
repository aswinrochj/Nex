import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../settings/data/settings_repository.dart';
import '../data/money_repository.dart';
import '../domain/money_book.dart';
import '../domain/money_report.dart';
import '../domain/money_settings.dart';
import 'balance_dialog.dart';
import 'period_bar.dart';

/// The balance, limits and entries of one month.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  /// Null while the page follows the current month, also into a new one.
  LocalDate? _picked;

  void _show(LocalDate month) => setState(
    () =>
        _picked = month == ref.read(todayProvider).firstOfMonth ? null : month,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Money'),
        actions: [
          IconButton(
            tooltip: 'Report',
            icon: const Icon(Icons.pie_chart_outline),
            onPressed: () => context.push(Routes.moneyReport),
          ),
          IconButton(
            tooltip: 'Money settings',
            icon: const Icon(Icons.tune),
            onPressed: () => context.push(Routes.moneySettings),
          ),
          const SizedBox(width: Insets.xs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add spending'),
        onPressed: () => context.push(Routes.newMoneyEntry(income: false)),
      ),
      body: AsyncValueView(
        value: ref.watch(moneyBookProvider),
        onRetry: () => ref.invalidate(moneyBookProvider),
        builder: _content,
      ),
    );
  }

  Widget _content(MoneyBook book) {
    final today = ref.watch(todayProvider);
    final settings = ref.watch(settingsProvider).money;
    final shown = _picked ?? today.firstOfMonth;
    final isCurrent = shown == today.firstOfMonth;
    final month = book.month(shown);
    final entries = month.totals.entries;
    final hasLimits =
        settings.monthlyLimit != null || settings.categoryLimits.isNotEmpty;

    return PageBody(
      children: [
        PeriodBar(
          title: formatMonth(shown),
          unit: 'month',
          onPrevious: () => _show(shown.addMonths(-1)),
          onNext: isCurrent ? null : () => _show(shown.addMonths(1)),
        ),
        const SizedBox(height: Insets.sm),
        _BalanceCard(
          month: month,
          isCurrent: isCurrent,
          settings: settings,
          unrecorded: book.unrecorded(shown),
          onAskBalance: () => isCurrent
              ? askForCurrentBalance(context, ref)
              : askForOpening(context, ref, shown),
          onEditOpening: () => askForOpening(context, ref, shown),
        ),
        const SizedBox(height: Insets.md),
        OutlinedButton.icon(
          icon: const Icon(Icons.south_west),
          label: const Text('Add money received'),
          onPressed: () => context.push(Routes.newMoneyEntry(income: true)),
        ),
        if (hasLimits) ...[
          const SectionHeader('Spending limits'),
          _LimitsCard(month: month, settings: settings, today: today),
        ] else if (isCurrent && !book.isEmpty) ...[
          const SizedBox(height: Insets.md),
          Card(
            child: ListTile(
              leading: const Icon(Icons.speed),
              title: const Text('Set a spending limit'),
              subtitle: const Text('See how much you can spend each day'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.moneySettings),
            ),
          ),
        ],
        if (entries.isEmpty) ...[
          const SizedBox(height: Insets.md),
          const Card(
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No entries',
              message:
                  'What you spend and receive in this month will be listed '
                  'here.',
            ),
          ),
        ],
        for (final (index, entry) in entries.indexed) ...[
          if (index == 0 || entries[index - 1].date != entry.date)
            SectionHeader(formatRelative(entry.date, today))
          else
            const SizedBox(height: Insets.xs),
          _EntryTile(entry, settings: settings),
        ],
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.month,
    required this.isCurrent,
    required this.settings,
    required this.unrecorded,
    required this.onAskBalance,
    required this.onEditOpening,
  });

  final MonthMoney month;
  final bool isCurrent;
  final MoneySettings settings;
  final int? unrecorded;
  final VoidCallback onAskBalance;
  final VoidCallback onEditOpening;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final format = settings.currency.format;
    final balance = month.balance;
    final isLow = isCurrent && balance != null && settings.isLow(balance);
    final ink = isLow ? scheme.onErrorContainer : scheme.onPrimaryContainer;
    final missing = unrecorded ?? 0;

    return Card(
      color: isLow ? scheme.errorContainer : scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCurrent ? 'In your bank account' : 'At the end of the month',
                style: theme.textTheme.labelLarge?.copyWith(color: ink),
              ),
              if (balance == null) ...[
                const SizedBox(height: Insets.xs),
                Text(
                  isCurrent
                      ? 'Enter your balance to see what is left.'
                      : 'The balance of this month was not entered.',
                ),
                const SizedBox(height: Insets.sm),
                FilledButton(
                  onPressed: onAskBalance,
                  child: const Text('Enter balance'),
                ),
              ] else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    format(balance),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (isLow)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Insets.sm),
                  child: Row(
                    spacing: Insets.sm,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: ink),
                      Expanded(
                        child: Text(
                          'Low balance: below '
                          '${format(settings.lowBalance!)}',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Insets.sm),
              if (month.opening case final opening?)
                _Line('Start of the month', format(opening)),
              _Line('Received', format(month.totals.received)),
              _Line('Spent', format(month.totals.spent)),
              if (missing != 0) ...[
                const SizedBox(height: Insets.sm),
                Text(
                  missing > 0
                      ? '${format(missing)} more left your account than you '
                            'entered.'
                      : '${format(-missing)} more was in your account than '
                            'your entries say.',
                ),
              ],
              if (balance != null)
                Wrap(
                  children: [
                    if (isCurrent)
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: ink),
                        onPressed: onAskBalance,
                        child: const Text('Correct balance'),
                      ),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: ink),
                      onPressed: onEditOpening,
                      child: const Text('Change start'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        spacing: Insets.sm,
        children: [
          Expanded(child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    ),
  );
}

class _LimitsCard extends StatelessWidget {
  const _LimitsCard({
    required this.month,
    required this.settings,
    required this.today,
  });

  final MonthMoney month;
  final MoneySettings settings;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final format = settings.currency.format;
    final limit = settings.monthlyLimit;
    final perDay = limit == null ? null : month.perDay(limit, today);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Insets.md,
          children: [
            if (limit != null)
              _LimitBar(
                label: 'All spending',
                spent: month.totals.spent,
                limit: limit,
                format: format,
                note: perDay == null
                    ? null
                    : 'You can spend ${format(perDay ~/ 100 * 100)} a day '
                          'until the end of the month.',
              ),
            for (final MapEntry(key: category, value: limit)
                in settings.categoryLimits.entries)
              _LimitBar(
                label: category.label,
                spent: month.totals.sumOf(category),
                limit: limit,
                format: format,
              ),
          ],
        ),
      ),
    );
  }
}

class _LimitBar extends StatelessWidget {
  const _LimitBar({
    required this.label,
    required this.spent,
    required this.limit,
    required this.format,
    this.note,
  });

  final String label;
  final int spent;
  final int limit;
  final String Function(int) format;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isOver = spent > limit;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Insets.xs,
        children: [
          Text(label, style: theme.textTheme.titleSmall),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: math.min(1, spent / limit),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: isOver ? scheme.error : scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          Text(
            '${format(spent)} of ${format(limit)} spent, '
            '${isOver ? '${format(spent - limit)} over' : '${format(limit - spent)} left'}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isOver ? scheme.error : scheme.onSurfaceVariant,
            ),
          ),
          if (note != null) Text(note!),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.entry, {required this.settings});

  final MoneyEntry entry;
  final MoneySettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = entry.category;
    final amount = settings.currency.format(entry.amount);
    return Card(
      child: ListTile(
        leading: Icon(category.icon),
        title: Text(entry.note ?? category.label),
        subtitle: entry.note == null ? null : Text(category.label),
        trailing: Text(
          category.isIncome ? '+$amount' : '-$amount',
          semanticsLabel: '$amount ${category.isIncome ? 'received' : 'spent'}',
          style: theme.textTheme.titleMedium,
        ),
        onTap: () => context.push(Routes.moneyEntry(entry.id)),
      ),
    );
  }
}
