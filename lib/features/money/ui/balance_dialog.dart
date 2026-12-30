import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/layout.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../settings/data/settings_repository.dart';
import '../data/money_repository.dart';
import '../domain/money_amount.dart';

/// Asks what is in the bank account now.
Future<void> askForCurrentBalance(BuildContext context, WidgetRef ref) async {
  final book = await ref.read(moneyRepositoryProvider).read();
  if (!context.mounted) return;
  final today = ref.read(todayProvider);
  final month = book.month(today);
  final balance = month.balance;
  final count = month.totals.entries.length;
  await _ask(
    context,
    ref,
    title: 'How much is in your bank account?',
    message: balance != null
        ? 'If this is not what your entries say, the difference is added as '
              'an entry called "Balance correction".'
        : count > 0
        ? 'Enter what it is now. Your ${count == 1 ? 'entry' : '$count entries'}'
              ' of this month will not be counted twice.'
        : 'From now on your balance is worked out from this amount and '
              'what you add.',
    expected: balance ?? book.expectedOpening(today),
    save: ref.read(moneyRepositoryProvider).setCurrent,
  );
}

/// Asks what was in the bank account when [month] began.
Future<void> askForOpening(
  BuildContext context,
  WidgetRef ref,
  LocalDate month,
) async {
  final book = await ref.read(moneyRepositoryProvider).read();
  if (!context.mounted) return;
  await _ask(
    context,
    ref,
    title: 'Balance on ${formatDate(month)}',
    message: 'What was in your bank account when the month started?',
    initial: book.openings[month],
    expected: book.expectedOpening(month),
    save: (amount) =>
        ref.read(moneyRepositoryProvider).setOpening(month, amount),
  );
}

Future<void> _ask(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required Future<void> Function(int amount) save,
  int? initial,
  int? expected,
}) async {
  final amount = await showDialog<int>(
    context: context,
    builder: (context) => _BalanceDialog(
      title: title,
      message: message,
      initial: initial,
      expected: expected,
      currency: ref.read(settingsProvider).money.currency,
    ),
  );
  if (amount == null) return;
  try {
    await save(amount);
  } on Object {
    if (context.mounted) showMessage(context, 'This could not be saved.');
  }
}

class _BalanceDialog extends StatefulWidget {
  const _BalanceDialog({
    required this.title,
    required this.message,
    required this.initial,
    required this.expected,
    required this.currency,
  });

  final String title;
  final String message;
  final int? initial;

  /// What the entries add up to, offered as an answer.
  final int? expected;
  final Currency currency;

  @override
  State<_BalanceDialog> createState() => _BalanceDialogState();
}

class _BalanceDialogState extends State<_BalanceDialog> {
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
    final amount = parseAmount(_amount.text, allowNegative: true);
    if (amount == null) {
      setState(() => _error = 'Enter an amount, such as 2500');
    } else {
      Navigator.pop(context, amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expected = widget.expected;
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: Insets.md,
        children: [
          Text(widget.message),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: InputDecoration(
              labelText: 'Balance',
              prefixText: widget.currency.symbol,
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
          if (expected != null && expected != widget.initial)
            ActionChip(
              avatar: const Icon(Icons.calculate_outlined),
              label: Text(
                'By your entries: ${widget.currency.format(expected)}',
              ),
              onPressed: () => _amount.text = amountForInput(expected),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Not now'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

/// Asks for the balance by itself when the app is opened in a new month. If
/// the user is busy on another screen, it waits for the next time.
class BalanceQuestion extends ConsumerStatefulWidget {
  const BalanceQuestion({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BalanceQuestion> createState() => _BalanceQuestionState();
}

class _BalanceQuestionState extends ConsumerState<BalanceQuestion> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(balanceQuestionProvider, (_, month) {
      if (month != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _ask(month));
      }
    }, fireImmediately: true);
  }

  Future<void> _ask(LocalDate month) async {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    unawaited(ref.read(settingsRepositoryProvider).setMoneyAskedIn(month));
    await askForCurrentBalance(context, ref);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
