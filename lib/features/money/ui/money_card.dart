import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/utilities/clock.dart';
import '../../settings/data/settings_repository.dart';
import '../data/money_repository.dart';

/// The balance on the home screen. It turns red when the balance is low.
class MoneyCard extends ConsumerWidget {
  const MoneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(moneyBookProvider).value;
    final settings = ref.watch(settingsProvider).money;
    final scheme = Theme.of(context).colorScheme;
    final month = book?.month(ref.watch(todayProvider));
    final balance = month?.balance;
    final isLow = balance != null && settings.isLow(balance);
    final spent = settings.currency.format(month?.totals.spent ?? 0);

    return Card(
      color: isLow ? scheme.errorContainer : null,
      child: ListTile(
        textColor: isLow ? scheme.onErrorContainer : null,
        iconColor: isLow ? scheme.onErrorContainer : scheme.primary,
        leading: Icon(
          isLow
              ? Icons.warning_amber_rounded
              : Icons.account_balance_wallet_outlined,
        ),
        title: Text(
          balance == null
              ? 'Money'
              : isLow
              ? 'Low balance: ${settings.currency.format(balance)}'
              : 'Balance: ${settings.currency.format(balance)}',
        ),
        subtitle: Text(
          balance != null
              ? '$spent spent this month'
              : book?.isEmpty ?? true
              ? 'Track your balance and what you spend'
              : 'Enter your bank balance for this month',
        ),
        trailing: IconButton(
          tooltip: 'Add spending',
          icon: const Icon(Icons.add),
          onPressed: () => context.push(Routes.newMoneyEntry(income: false)),
        ),
        onTap: () => context.push(Routes.money),
      ),
    );
  }
}
