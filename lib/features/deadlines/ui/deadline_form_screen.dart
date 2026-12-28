import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../data/deadline_repository.dart';
import '../domain/deadline_enums.dart';

typedef _Existing = ({
  Deadline deadline,
  List<ReminderSpec> reminders,
  String notes,
});

class DeadlineFormScreen extends ConsumerWidget {
  const DeadlineFormScreen({this.id, super.key});

  /// Null for a new deadline.
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return const _Form();
    return FormLoader<_Existing>(
      load: () async {
        final deadline = await ref.read(deadlineRepositoryProvider).find(id!);
        if (deadline == null) return null;
        final owner = RecordRef(RecordType.deadline, id!);
        return (
          deadline: deadline,
          reminders: await ref.read(reminderRepositoryProvider).read(owner),
          notes: await ref.read(noteRepositoryProvider).readSingle(owner),
        );
      },
      builder: (existing) => _Form(existing: existing),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.existing});

  final _Existing? existing;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _existing = widget.existing?.deadline;
  late final _title = TextEditingController(text: _existing?.title);
  late final _link = TextEditingController(text: _existing?.link);
  late final _description = TextEditingController(text: _existing?.description);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late var _category = _existing?.category ?? DeadlineCategory.assignment;
  late var _priority = _existing?.priority ?? Priority.medium;
  late var _status = _existing?.status ?? DeadlineStatus.pending;
  late var _date = _existing?.date;
  late var _time = _existing?.time;
  late var _reminders =
      widget.existing?.reminders ??
      ref.read(settingsProvider).remindersFor(ReminderGroup.deadline);

  @override
  void dispose() {
    _title.dispose();
    _link.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    return ref
        .read(deadlineRepositoryProvider)
        .save(
          Deadline(
            id: _existing?.id ?? newId(),
            title: _title.text.trim(),
            description: blankToNull(_description.text),
            link: blankToNull(_link.text),
            category: _category,
            date: _date!,
            time: _time,
            priority: _priority,
            status: _status,
            completedAt: _existing?.completedAt,
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
          reminders: _reminders,
          notes: _notes.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: _existing == null ? 'New deadline' : 'Edit deadline',
      onSave: _save,
      children: [
        AppTextField(
          controller: _title,
          label: 'Title',
          validator: requiredText('Title'),
        ),
        EnumField(
          label: 'Category',
          values: DeadlineCategory.values,
          labelOf: (c) => c.label,
          value: _category,
          onChanged: (c) => _category = c,
        ),
        DateField(
          label: 'Date',
          value: _date,
          isRequired: true,
          onChanged: (date) => _date = date,
        ),
        TimeField(
          label: 'Time (optional)',
          value: _time,
          onChanged: (time) => setState(() => _time = time),
        ),
        EnumField(
          label: 'Priority',
          values: Priority.values,
          labelOf: (p) => p.label,
          value: _priority,
          onChanged: (p) => _priority = p,
        ),
        EnumField(
          label: 'Status',
          values: DeadlineStatus.values,
          labelOf: (s) => s.label,
          value: _status,
          onChanged: (s) => _status = s,
        ),
        ReminderField(
          value: _reminders,
          hasTime: _time != null,
          onChanged: (reminders) => _reminders = reminders,
        ),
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
