import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_info.dart';
import '../../../app/constants/layout.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/money_amount.dart';
import '../domain/money_category.dart';

/// The low balance warning, spending limits, the monthly question and the
/// currency.
class MoneySettingsScreen extends ConsumerWidget {
  const MoneySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final money = ref.watch(settingsProvider).money;
    final save = ref.read(settingsRepositoryProvider).setMoney;
    final format = money.currency.format;

    /// Asks for a limit and passes it on. An empty answer removes it.
    Future<void> edit(
      String title,
      int? current,
      Future<void> Function(int?) onChanged,
    ) async {
      final answer = await showDialog<({int? amount})>(
        context: context,
        builder: (context) =>
            _LimitDialog(title: title, initial: current, money: money.currency),
      );
      if (answer != null) await onChanged(answer.amount);
    }

    Widget limitTile(
      IconData icon,
      String title,
      int? value, {
      required String none,
      required Future<void> Function(int?) onChanged,
    }) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value == null ? none : format(value)),
      trailing: const Icon(Icons.edit_outlined),
      onTap: () => edit(title, value, onChanged),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Money settings')),
      body: PageBody(
        children: [
          const SectionHeader('Balance'),
          Card(
            child: Column(
              children: [
                limitTile(
                  Icons.warning_amber_rounded,
                  'Warn me when the balance is below',
                  money.lowBalance,
                  none: 'No warning',
                  onChanged: (amount) =>
                      save(money.copyWith(lowBalance: () => amount)),
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_none),
                  title: const Text('Ask for my balance on the 1st'),
                  subtitle: const Text(
                    'With a notification at 9:00 AM and when you open the app',
                  ),
                  value: money.asksMonthly,
                  onChanged: (value) =>
                      save(money.copyWith(asksMonthly: value)),
                ),
              ],
            ),
          ),
          const SectionHeader('Spending limits per month'),
          Card(
            child: Column(
              children: [
                limitTile(
                  Icons.speed,
                  'All spending',
                  money.monthlyLimit,
                  none: 'No limit',
                  onChanged: (amount) =>
                      save(money.copyWith(monthlyLimit: () => amount)),
                ),
                for (final category in MoneyCategory.of(income: false)) ...[
                  const Divider(),
                  limitTile(
                    category.icon,
                    category.label,
                    money.categoryLimits[category],
                    none: 'No limit',
                    onChanged: (amount) => save(
                      money.copyWith(
                        categoryLimits: {
                          for (final c in MoneyCategory.of(income: false))
                            c: ?(c == category
                                ? amount
                                : money.categoryLimits[c]),
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Currency'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(money.currency.label),
              subtitle: const Text('Amounts are not converted'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final picked = await chooseFrom(
                  context,
                  title: 'Currency',
                  values: Currency.values,
                  labelOf: (c) => '${c.label} (${c.symbol.trim()})',
                  selected: money.currency,
                );
                if (picked != null) {
                  await save(money.copyWith(currency: picked));
                }
              },
            ),
          ),
          const SizedBox(height: Insets.md),
          Text(
            '${ref.watch(appInfoProvider).name} is not connected to your '
            'bank. It works only with what you '
            'enter, and that stays on this phone.',
          ),
        ],
      ),
    );
  }
}

class _LimitDialog extends StatefulWidget {
  const _LimitDialog({
    required this.title,
    required this.initial,
    required this.money,
  });

  final String title;
  final int? initial;
  final Currency money;

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  late final _amount = TextEditingController(
    text: widget.initial == null ? '' : amountForInput(widget.initial!),
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final text = blankToNull(_amount.text);
    final amount = text == null ? null : parseAmount(text);
    if (text != null && amount == null) {
      setState(() => _error = 'Enter an amount, such as 500');
    } else {
      Navigator.pop(context, (amount: amount == 0 ? null : amount));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: TextField(
        controller: _amount,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Amount',
          prefixText: widget.money.symbol,
          helperText: 'Leave it empty for none',
          errorText: _error,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
