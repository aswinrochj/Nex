import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/record_loader.dart';
import '../../settings/data/settings_repository.dart';
import '../data/money_repository.dart';
import '../domain/money_amount.dart';
import '../domain/money_category.dart';

/// Adds or edits money spent or received.
class MoneyEntryScreen extends ConsumerWidget {
  const MoneyEntryScreen({this.id, this.isIncome = false, super.key});

  /// Null for a new entry.
  final String? id;

  /// What a new entry starts as.
  final bool isIncome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return _Form(isIncome: isIncome);
    return FormLoader<MoneyEntry>(
      load: () => ref.read(moneyRepositoryProvider).find(id!),
      builder: (entry) =>
          _Form(existing: entry, isIncome: entry.category.isIncome),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.isIncome, this.existing});

  final MoneyEntry? existing;
  final bool isIncome;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _existing = widget.existing;
  late final _amount = TextEditingController(
    text: _existing == null ? '' : amountForInput(_existing.amount),
  );
  late final _note = TextEditingController(text: _existing?.note);
  late var _category =
      _existing?.category ?? MoneyCategory.of(income: widget.isIncome).first;
  late LocalDate _date = _existing?.date ?? ref.read(todayProvider);

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    return ref
        .read(moneyRepositoryProvider)
        .save(
          MoneyEntry(
            id: _existing?.id ?? newId(),
            amount: parseAmount(_amount.text)!,
            category: _category,
            date: _date,
            note: blankToNull(_note.text),
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
  }

  Future<bool> _delete() async {
    final agreed = await confirm(
      context,
      title: 'Delete this entry?',
      message: 'Your balance will be calculated without it.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (agreed) await ref.read(moneyRepositoryProvider).delete(_existing!.id);
    return agreed;
  }

  /// What this month's balance becomes with this entry.
  int? get _balanceAfter {
    final amount = parseAmount(_amount.text);
    final today = ref.watch(todayProvider);
    final balance = ref.watch(moneyBookProvider).value?.month(today).balance;
    if (amount == null || balance == null) return null;
    int effect(MoneyCategory category, int amount) =>
        category.isIncome ? amount : -amount;
    final month = today.firstOfMonth;
    final before = _existing;
    if (_date.firstOfMonth != month) return null;
    return balance +
        effect(_category, amount) -
        (before == null || before.date.firstOfMonth != month
            ? 0
            : effect(before.category, before.amount));
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).money;
    final theme = Theme.of(context);
    final isIncome = _category.isIncome;
    final after = _balanceAfter;
    final isLow = after != null && settings.isLow(after);
    return FormScaffold(
      title: _existing != null
          ? 'Edit entry'
          : isIncome
          ? 'Money received'
          : 'Money spent',
      onSave: _save,
      onDelete: _existing == null ? null : _delete,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Spent')),
            ButtonSegment(value: true, label: Text('Received')),
          ],
          selected: {isIncome},
          onSelectionChanged: (selection) => setState(
            () => _category = MoneyCategory.of(income: selection.single).first,
          ),
        ),
        TextFormField(
          controller: _amount,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Amount',
            prefixText: settings.currency.symbol,
            helperText: after == null
                ? null
                : 'Leaves ${settings.currency.format(after)} in your account'
                      '${isLow ? ', which is low' : ''}',
            helperMaxLines: 3,
            helperStyle: isLow
                ? TextStyle(color: theme.colorScheme.error)
                : null,
          ),
          validator: (text) => (parseAmount(text ?? '') ?? 0) > 0
              ? null
              : 'Enter an amount, such as 250',
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          controller: _note,
          label: isIncome ? 'What is it for?' : 'What did you spend it on?',
        ),
        EnumField(
          // The list of choices depends on this.
          key: ValueKey(isIncome),
          label: 'Category',
          values: MoneyCategory.of(income: isIncome),
          labelOf: (category) => category.label,
          value: _category,
          onChanged: (value) => setState(() => _category = value),
        ),
        DateField(
          label: 'Date',
          value: _date,
          isRequired: true,
          validator: (date) => date! > ref.read(todayProvider)
              ? 'Add it when the day has come'
              : null,
          onChanged: (value) => setState(() => _date = value!),
        ),
      ],
    );
  }
}
