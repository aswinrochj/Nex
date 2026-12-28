import 'package:flutter/material.dart';

import '../../../app/constants/layout.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/fields.dart';
import '../domain/reminder_spec.dart';
import 'custom_reminder_dialog.dart';

/// Edits a list of reminders, inside or outside a form.
class ReminderField extends StatelessWidget {
  const ReminderField({
    required this.value,
    required this.onChanged,
    this.kinds = ReminderKind.values,
    this.hasDate = true,
    this.hasTime = true,
    super.key,
  });

  final List<ReminderSpec> value;
  final ValueChanged<List<ReminderSpec>> onChanged;

  /// The kinds that can be added.
  final List<ReminderKind> kinds;

  /// Whether the record has a date and a time. Without them some reminders
  /// cannot fire, which the field points out.
  final bool hasDate;
  final bool hasTime;

  String? _problem(List<ReminderSpec> specs) {
    if (!hasDate && specs.any((spec) => !spec.isCustom)) {
      return 'Reminders before the deadline need a deadline date.';
    }
    if (!hasTime &&
        specs.any((spec) => spec.kind == ReminderKind.minutesBefore)) {
      return 'Reminders minutes or hours before need a time.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<List<ReminderSpec>>(
      initialValue: value,
      builder: (field) {
        final specs = field.value!;
        void change(List<ReminderSpec> next) {
          field.didChange(next);
          onChanged(next);
        }

        return InputDecorator(
          decoration: InputDecoration(
            labelText: 'Reminders',
            helperText: _problem(specs),
            helperMaxLines: 3,
          ),
          child: Wrap(
            spacing: Insets.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final spec in specs)
                InputChip(
                  label: Text(spec.label),
                  deleteButtonTooltipMessage: 'Remove reminder',
                  onDeleted: () => change([
                    for (final other in specs)
                      if (other != spec) other,
                  ]),
                ),
              ActionChip(
                avatar: const Icon(Icons.add),
                label: const Text('Add reminder'),
                onPressed: () async {
                  final spec = await _choose(context);
                  if (spec != null && !specs.contains(spec)) {
                    change([...specs, spec]);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<ReminderSpec?> _choose(BuildContext context) async {
    if (kinds.length == 1 && kinds.single == ReminderKind.absolute) {
      return askForCustomReminder(context);
    }
    final choice = await chooseFrom<_Choice>(
      context,
      title: 'Remind me',
      values: [
        for (final choice in _Choice.values)
          if (choice.kind == null || kinds.contains(choice.kind)) choice,
      ],
      labelOf: (choice) => choice.label,
    );
    if (choice == null || !context.mounted) return null;

    var (kind, amount) = (choice.kind, choice.amount);
    if (kind == ReminderKind.absolute) return askForCustomReminder(context);
    if (kind == null) {
      final other = await showDialog<(ReminderKind, int)>(
        context: context,
        builder: (context) => _AmountDialog([
          for (final unit in _Unit.values)
            if (kinds.contains(unit.kind)) unit,
        ]),
      );
      if (other == null || !context.mounted) return null;
      (kind, amount) = other;
    }
    if (kind == ReminderKind.minutesBefore) {
      return ReminderSpec.minutesBefore(amount);
    }
    final time = await pickTime(context, initial: const LocalTime(9, 0));
    return time == null ? null : ReminderSpec.daysBefore(amount, time);
  }
}

enum _Choice {
  custom('Custom message, date and time', ReminderKind.absolute),
  onTheDay('On the day', ReminderKind.daysBefore),
  dayBefore('1 day before', ReminderKind.daysBefore, 1),
  fourDaysBefore('4 days before', ReminderKind.daysBefore, 4),
  weekBefore('1 week before', ReminderKind.daysBefore, 7),
  atStart('At the start time', ReminderKind.minutesBefore),
  minutes15('15 minutes before', ReminderKind.minutesBefore, 15),
  hour('1 hour before', ReminderKind.minutesBefore, 60),
  hours3('3 hours before', ReminderKind.minutesBefore, 180),
  other('Another time before');

  const _Choice(this.label, [this.kind, this.amount = 0]);
  final String label;

  /// Null if the user chooses the unit.
  final ReminderKind? kind;
  final int amount;
}

enum _Unit {
  days('Days', ReminderKind.daysBefore, 1, 365),
  weeks('Weeks', ReminderKind.daysBefore, 7, 52),
  hours('Hours', ReminderKind.minutesBefore, 60, 720),
  minutes('Minutes', ReminderKind.minutesBefore, 1, 1440);

  const _Unit(this.label, this.kind, this.size, this.most);
  final String label;
  final ReminderKind kind;

  /// How many days or minutes one of these is.
  final int size;
  final int most;
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog(this.units);

  final List<_Unit> units;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _controller = TextEditingController();
  late var _unit = widget.units.first;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = int.tryParse(_controller.text.trim());
    if (amount == null || amount < 1 || amount > _unit.most) {
      setState(() => _error = 'Enter a number from 1 to ${_unit.most}');
    } else {
      Navigator.pop(context, (_unit.kind, amount * _unit.size));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('How long before?'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Insets.md,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Number', errorText: _error),
            onSubmitted: (_) => _submit(),
          ),
          EnumField(
            label: 'Unit',
            values: widget.units,
            labelOf: (unit) => unit.label,
            value: _unit,
            onChanged: (unit) => setState(() {
              _unit = unit;
              _error = null;
            }),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Next')),
      ],
    );
  }
}
