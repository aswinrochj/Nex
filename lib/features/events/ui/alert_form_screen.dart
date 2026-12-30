import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../../settings/data/settings_repository.dart';
import '../data/event_repository.dart';
import '../domain/event_enums.dart';
import '../domain/repeating_alert.dart';
import 'weekday_field.dart';

/// A short form for something that repeats every day or on some weekdays. It
/// saves an ordinary event, which can be edited like any other.
class AlertFormScreen extends ConsumerStatefulWidget {
  const AlertFormScreen({super.key});

  @override
  ConsumerState<AlertFormScreen> createState() => _AlertFormScreenState();
}

class _AlertFormScreenState extends ConsumerState<AlertFormScreen> {
  final _name = TextEditingController();
  final _link = TextEditingController();
  var _recurrence = Recurrence.weekly;
  var _weekdays = 0;
  LocalTime? _time;
  late List<ReminderSpec> _reminders = ref
      .read(settingsProvider)
      .remindersFor(ReminderGroup.contest);

  @override
  void dispose() {
    _name.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    final weekdays = _recurrence == Recurrence.weekly ? _weekdays : 0;
    return ref
        .read(eventRepositoryProvider)
        .save(
          Event(
            id: newId(),
            name: _name.text.trim(),
            category: EventCategory.contest,
            date: firstAlertDay(LocalDate.of(now), weekdays),
            startTime: _time,
            link: blankToNull(_link.text),
            recurrence: _recurrence,
            recurrenceInterval: 1,
            recurrenceWeekdays: weekdays,
            leapDayRule: LeapDayRule.feb28,
            createdAt: now,
            updatedAt: now,
          ),
          reminders: _reminders,
          notes: '',
        );
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: 'New alert',
      onSave: _save,
      children: [
        AppTextField(
          controller: _name,
          label: 'Name',
          hint: 'Weekly coding contest',
          validator: requiredText('Name'),
        ),
        SegmentedButton<Recurrence>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: Recurrence.weekly, label: Text('Every week')),
            ButtonSegment(value: Recurrence.daily, label: Text('Every day')),
          ],
          selected: {_recurrence},
          onSelectionChanged: (selection) =>
              setState(() => _recurrence = selection.single),
        ),
        if (_recurrence == Recurrence.weekly)
          WeekdayField(
            value: _weekdays,
            validator: (days) => days == 0 ? 'Choose at least one day' : null,
            onChanged: (days) => _weekdays = days,
          ),
        TimeField(
          label: 'Start time',
          value: _time,
          isRequired: true,
          onChanged: (time) => _time = time,
        ),
        ReminderField(
          value: _reminders,
          // One at a fixed date would not repeat.
          kinds: const [ReminderKind.daysBefore, ReminderKind.minutesBefore],
          onChanged: (reminders) => _reminders = reminders,
        ),
        AppTextField(
          controller: _link,
          label: 'Link (optional)',
          hint: 'https://',
          keyboardType: TextInputType.url,
          validator: optionalUrl,
        ),
      ],
    );
  }
}
