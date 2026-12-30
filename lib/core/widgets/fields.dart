import 'package:flutter/material.dart';

import '../domain/local_date.dart';
import '../utilities/formats.dart';

/// A text field with the app's defaults.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    this.validator,
    this.multiline = false,
    this.keyboardType,
    this.hint,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final bool multiline;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? 8 : 1,
      keyboardType: multiline ? TextInputType.multiline : keyboardType,
      textCapitalization: keyboardType == null
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: multiline,
      ),
    );
  }
}

class EnumField<T extends Enum> extends StatelessWidget {
  const EnumField({
    required this.label,
    required this.values,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final List<T> values;
  final String Function(T) labelOf;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final value in values)
          DropdownMenuItem(value: value, child: Text(labelOf(value))),
      ],
      onChanged: (value) => onChanged(value as T),
    );
  }
}

/// A read-only field that opens a picker, with a button to clear it.
class _PickerField<T> extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.icon,
    required this.value,
    required this.format,
    required this.pick,
    required this.onChanged,
    required this.isRequired,
    this.validator,
    super.key,
  });

  final String label;
  final IconData icon;
  final T? value;
  final String Function(T) format;
  final Future<T?> Function(BuildContext, T? current) pick;
  final ValueChanged<T?> onChanged;
  final bool isRequired;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: value,
      validator: (current) => current == null && isRequired
          ? '$label is required'
          : validator?.call(current),
      builder: (field) {
        void change(T? next) {
          field.didChange(next);
          onChanged(next);
        }

        final current = field.value;
        return Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final picked = await pick(context, current);
              if (picked != null) change(picked);
            },
            child: InputDecorator(
              isEmpty: current == null,
              decoration: InputDecoration(
                labelText: label,
                errorText: field.errorText,
                suffixIcon: current != null && !isRequired
                    ? IconButton(
                        tooltip: 'Clear ${label.toLowerCase()}',
                        icon: const Icon(Icons.close),
                        onPressed: () => change(null),
                      )
                    : Icon(icon),
              ),
              child: current == null ? null : Text(format(current)),
            ),
          ),
        );
      },
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.isRequired = false,
    this.validator,
    super.key,
  });

  final String label;
  final LocalDate? value;
  final ValueChanged<LocalDate?> onChanged;
  final bool isRequired;
  final FormFieldValidator<LocalDate>? validator;

  @override
  Widget build(BuildContext context) {
    return _PickerField<LocalDate>(
      label: label,
      icon: Icons.calendar_today_outlined,
      value: value,
      format: formatDate,
      isRequired: isRequired,
      validator: validator,
      onChanged: onChanged,
      pick: (context, current) => pickDate(context, initial: current),
    );
  }
}

class TimeField extends StatelessWidget {
  const TimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.isRequired = false,
    this.validator,
    super.key,
  });

  final String label;
  final LocalTime? value;
  final ValueChanged<LocalTime?> onChanged;
  final bool isRequired;
  final FormFieldValidator<LocalTime>? validator;

  @override
  Widget build(BuildContext context) {
    return _PickerField<LocalTime>(
      label: label,
      icon: Icons.schedule,
      value: value,
      format: formatTime,
      isRequired: isRequired,
      validator: validator,
      onChanged: onChanged,
      pick: (context, current) => pickTime(context, initial: current),
    );
  }
}

Future<LocalDate?> pickDate(BuildContext context, {LocalDate? initial}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: initial?.at() ?? DateTime.now(),
    firstDate: DateTime(1900),
    lastDate: DateTime(2100, 12, 31),
  );
  return picked == null ? null : LocalDate.of(picked);
}

Future<LocalTime?> pickTime(BuildContext context, {LocalTime? initial}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(
      hour: initial?.hour ?? 9,
      minute: initial?.minute ?? 0,
    ),
  );
  return picked == null ? null : LocalTime(picked.hour, picked.minute);
}
