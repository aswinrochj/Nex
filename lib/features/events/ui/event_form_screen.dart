import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/constants/layout.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/record_loader.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../../settings/data/settings_repository.dart';
import '../data/event_repository.dart';
import '../domain/event_enums.dart';
import '../domain/recurrence_text.dart';

typedef _Existing = ({Event event, List<ReminderSpec> reminders, String notes});

class EventFormScreen extends ConsumerWidget {
  const EventFormScreen({this.id, this.category, super.key});

  /// Null for a new event.
  final String? id;
  final EventCategory? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return _Form(category: category);
    return FormLoader<_Existing>(
      load: () async {
        final event = await ref.read(eventRepositoryProvider).find(id!);
        if (event == null) return null;
        final owner = RecordRef(RecordType.event, id!);
        return (
          event: event,
          reminders: await ref.read(reminderRepositoryProvider).read(owner),
          notes: await ref.read(noteRepositoryProvider).readSingle(owner),
        );
      },
      builder: (existing) => _Form(existing: existing),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.existing, this.category});

  final _Existing? existing;
  final EventCategory? category;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _existing = widget.existing?.event;
  late final _name = TextEditingController(text: _existing?.name);
  late final _person = TextEditingController(
    text: _existing?.personOrOrganizer,
  );
  late final _link = TextEditingController(text: _existing?.link);
  late final _location = TextEditingController(text: _existing?.location);
  late final _description = TextEditingController(text: _existing?.description);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late final _interval = TextEditingController(
    text: '${_existing?.recurrenceInterval ?? 1}',
  );
  late var _category =
      _existing?.category ?? widget.category ?? EventCategory.personal;
  late var _date = _existing?.date;
  late var _start = _existing?.startTime;
  late var _end = _existing?.endTime;
  late var _recurrence =
      _existing?.recurrence ??
      (_category.repeatsYearly ? Recurrence.yearly : Recurrence.none);
  late var _weekdays = _existing?.recurrenceWeekdays ?? 0;
  late var _until = _existing?.recurrenceUntil;
  late var _leapDayRule = _existing?.leapDayRule ?? LeapDayRule.feb28;
  late var _reminders = widget.existing?.reminders ?? _defaults();
  late var _keepReminders = widget.existing != null;
  late var _keepRecurrence = widget.existing != null;

  List<ReminderSpec> _defaults() => ref
      .read(settingsProvider)
      .remindersFor(ReminderGroup.forEvent(_category));

  @override
  void dispose() {
    for (final controller in [
      _name,
      _person,
      _location,
      _link,
      _description,
      _notes,
      _interval,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changeCategory(EventCategory category) => setState(() {
    _category = category;
    if (!_keepReminders) _reminders = _defaults();
    if (!_keepRecurrence) {
      _recurrence = category.repeatsYearly
          ? Recurrence.yearly
          : Recurrence.none;
    }
  });

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    final repeats = _recurrence != Recurrence.none;
    return ref
        .read(eventRepositoryProvider)
        .save(
          Event(
            id: _existing?.id ?? newId(),
            name: _name.text.trim(),
            category: _category,
            personOrOrganizer: blankToNull(_person.text),
            date: _date!,
            startTime: _start,
            endTime: _start == null ? null : _end,
            location: blankToNull(_location.text),
            link: blankToNull(_link.text),
            description: blankToNull(_description.text),
            recurrence: _recurrence,
            recurrenceInterval: repeats ? int.parse(_interval.text.trim()) : 1,
            recurrenceWeekdays: _recurrence == Recurrence.weekly
                ? _weekdays
                : 0,
            recurrenceUntil: repeats ? _until : null,
            leapDayRule: _leapDayRule,
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
          reminders: _reminders,
          notes: _notes.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final repeats = _recurrence != Recurrence.none;
    final isLeapDay = _date?.month == 2 && _date?.day == 29;

    return FormScaffold(
      title: _existing == null ? 'New event' : 'Edit event',
      onSave: _save,
      children: [
        EnumField(
          label: 'Category',
          values: EventCategory.values,
          labelOf: (c) => c.label,
          value: _category,
          onChanged: _changeCategory,
        ),
        AppTextField(
          controller: _name,
          label: 'Name',
          validator: requiredText('Name'),
        ),
        DateField(
          label: 'Date',
          value: _date,
          isRequired: true,
          onChanged: (date) => setState(() => _date = date),
        ),
        TimeField(
          label: 'Start time (optional)',
          value: _start,
          onChanged: (time) => setState(() => _start = time),
        ),
        if (_start != null)
          TimeField(
            label: 'End time (optional)',
            value: _end,
            validator: (end) => end != null && end.compareTo(_start!) <= 0
                ? 'Must be after the start time'
                : null,
            onChanged: (time) => _end = time,
          ),
        EnumField(
          // A new key shows the repeat that comes with the new category.
          key: _keepRecurrence ? null : ValueKey(_recurrence),
          label: 'Repeats',
          values: Recurrence.values,
          labelOf: (r) => r.label,
          value: _recurrence,
          onChanged: (r) => setState(() {
            _recurrence = r;
            _keepRecurrence = true;
          }),
        ),
        if (repeats)
          AppTextField(
            controller: _interval,
            label: 'Repeat every (${_recurrence.unit}s)',
            keyboardType: TextInputType.number,
            validator: (text) {
              final value = int.tryParse(text?.trim() ?? '');
              return value == null || value < 1 || value > 999
                  ? 'Enter a number from 1 to 999'
                  : null;
            },
          ),
        if (_recurrence == Recurrence.weekly)
          _WeekdayField(
            value: _weekdays,
            onChanged: (days) => _weekdays = days,
          ),
        if (repeats)
          DateField(
            label: 'Repeat until (optional)',
            value: _until,
            validator: (until) =>
                until != null && _date != null && until < _date!
                ? 'Must not be before the date'
                : null,
            onChanged: (date) => _until = date,
          ),
        if (_recurrence == Recurrence.yearly && isLeapDay)
          EnumField(
            label: 'In years without 29 February',
            values: LeapDayRule.values,
            labelOf: (r) => r.label,
            value: _leapDayRule,
            onChanged: (r) => _leapDayRule = r,
          ),
        ReminderField(
          key: _keepReminders
              ? null
              : ValueKey(ReminderGroup.forEvent(_category)),
          value: _reminders,
          hasTime: _start != null,
          onChanged: (reminders) {
            _reminders = reminders;
            _keepReminders = true;
          },
        ),
        AppTextField(controller: _person, label: 'Person or organizer'),
        AppTextField(controller: _location, label: 'Location'),
        AppTextField(
          controller: _link,
          label: 'Link',
          hint: 'https://',
          keyboardType: TextInputType.url,
          validator: optionalUrl,
        ),
        AppTextField(
          controller: _description,
          label: 'Description',
          multiline: true,
        ),
        AppTextField(controller: _notes, label: 'Notes', multiline: true),
      ],
    );
  }
}

/// Chooses weekdays as a bit mask. None selected means the start date's day.
class _WeekdayField extends StatelessWidget {
  const _WeekdayField({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return FormField<int>(
      initialValue: value,
      builder: (field) => InputDecorator(
        decoration: const InputDecoration(
          labelText: 'On these days',
          helperText: 'Leave empty to repeat on the weekday of the date.',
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
