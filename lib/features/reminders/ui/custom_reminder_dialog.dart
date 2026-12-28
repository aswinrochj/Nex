import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/layout.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/fields.dart';
import '../domain/reminder_spec.dart';

/// Asks for a message and a moment. Returns null if cancelled.
Future<ReminderSpec?> askForCustomReminder(BuildContext context) =>
    showDialog<ReminderSpec>(
      context: context,
      builder: (context) => const _CustomReminderDialog(),
    );

class _CustomReminderDialog extends ConsumerStatefulWidget {
  const _CustomReminderDialog();

  @override
  ConsumerState<_CustomReminderDialog> createState() =>
      _CustomReminderDialogState();
}

class _CustomReminderDialogState extends ConsumerState<_CustomReminderDialog> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  LocalDate? _date;
  LocalTime? _time;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String? _checkTime(LocalTime? time) {
    if (time == null) return 'Time is required';
    final now = ref.read(clockProvider)().toLocal();
    return _date != null && !_date!.at(time).isAfter(now)
        ? 'This time has already passed'
        : null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      ReminderSpec.absolute(
        _date!,
        _time!,
        message: blankToNull(_message.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Custom reminder'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Insets.md,
          children: [
            AppTextField(
              controller: _message,
              label: 'Message (optional)',
              hint: 'For example, pay the fee',
            ),
            DateField(
              label: 'Date',
              value: _date,
              isRequired: true,
              onChanged: (date) => _date = date,
            ),
            TimeField(
              label: 'Time',
              value: _time,
              validator: _checkTime,
              onChanged: (time) => _time = time,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
