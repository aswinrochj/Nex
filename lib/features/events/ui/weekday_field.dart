import 'package:flutter/material.dart';

import '../../../app/constants/layout.dart';
import '../domain/recurrence_text.dart';

/// Chooses weekdays as a bit mask, with Monday as bit 0.
class WeekdayField extends StatelessWidget {
  const WeekdayField({
    required this.value,
    required this.onChanged,
    this.helper,
    this.validator,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String? helper;
  final FormFieldValidator<int>? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<int>(
      initialValue: value,
      validator: validator,
      builder: (field) => InputDecorator(
        decoration: InputDecoration(
          labelText: 'On these days',
          helperText: helper,
          errorText: field.errorText,
        ),
        child: Wrap(
          spacing: Insets.sm,
          children: [
            for (final (index, name) in weekdayNames.indexed)
              FilterChip(
                label: Text(name),
                selected: field.value! & (1 << index) != 0,
                onSelected: (_) {
                  final next = field.value! ^ (1 << index);
                  field.didChange(next);
                  onChanged(next);
                },
              ),
          ],
        ),
      ),
    );
  }
}
