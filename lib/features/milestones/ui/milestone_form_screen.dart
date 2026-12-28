import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/record_loader.dart';
import '../../notes/data/note_repository.dart';
import '../../opportunities/data/opportunity_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../../settings/data/settings_repository.dart';
import '../data/milestone_repository.dart';
import '../domain/milestone_enums.dart';

typedef _Existing = ({
  Milestone milestone,
  List<ReminderSpec> reminders,
  String notes,
});

class MilestoneFormScreen extends ConsumerWidget {
  const MilestoneFormScreen.create({
    required String this.opportunityId,
    super.key,
  }) : id = null;
  const MilestoneFormScreen.edit({required String this.id, super.key})
    : opportunityId = null;

  final String? id;
  final String? opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return _Form(opportunityId: opportunityId!);
    return FormLoader<_Existing>(
      load: () async {
        final milestone = await ref.read(milestoneRepositoryProvider).find(id!);
        if (milestone == null) return null;
        final owner = RecordRef(RecordType.milestone, id!);
        return (
          milestone: milestone,
          reminders: await ref.read(reminderRepositoryProvider).read(owner),
          notes: await ref.read(noteRepositoryProvider).readSingle(owner),
        );
      },
      builder: (existing) => _Form(
        opportunityId: existing.milestone.opportunityId,
        existing: existing,
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.opportunityId, this.existing});

  final String opportunityId;
  final _Existing? existing;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _existing = widget.existing?.milestone;
  late final _title = TextEditingController(text: _existing?.title);
  late final _description = TextEditingController(text: _existing?.description);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late var _category = _existing?.category ?? MilestoneCategory.custom;
  late var _state = _existing?.state ?? MilestoneState.pending;
  late var _date = _existing?.date;
  late var _time = _existing?.time;
  late var _reminders = widget.existing?.reminders ?? _defaults();
  late var _keepReminders = widget.existing != null;

  List<ReminderSpec> _defaults() => ref
      .read(settingsProvider)
      .remindersFor(ReminderGroup.forMilestone(_category));

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changeCategory(MilestoneCategory category) => setState(() {
    // Fill in the title until the user has written their own.
    final title = _title.text.trim();
    if (title.isEmpty || title == _category.label) {
      _title.text = category == MilestoneCategory.custom ? '' : category.label;
    }
    _category = category;
    if (!_keepReminders) _reminders = _defaults();
  });

  Future<void> _save() async {
    if (_category == MilestoneCategory.registrationDeadline) {
      final opportunity = await ref
          .read(opportunityRepositoryProvider)
          .find(widget.opportunityId);
      final other = opportunity?.registrationDeadline;
      if (other != null && other.id != _existing?.id) {
        throw const AppException(
          'This opportunity already has a registration deadline. Edit that '
          'one, or choose another category.',
        );
      }
    }
    final now = ref.read(clockProvider)();
    await ref
        .read(milestoneRepositoryProvider)
        .save(
          Milestone(
            id: _existing?.id ?? newId(),
            opportunityId: widget.opportunityId,
            title: _title.text.trim(),
            description: blankToNull(_description.text),
            category: _category,
            date: _date!,
            time: _time,
            state: _state,
            completedAt: _state == MilestoneState.completed
                ? _existing?.completedAt ?? now
                : null,
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
          reminders: _reminders,
          notes: _notes.text,
        );
  }

  Future<bool> _delete() async {
    final delete = await confirm(
      context,
      title: 'Delete milestone?',
      message: 'Its reminders and notes are deleted too.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (delete) {
      await ref.read(milestoneRepositoryProvider).delete(_existing!.id);
    }
    return delete;
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: _existing == null ? 'New milestone' : 'Edit milestone',
      onSave: _save,
      onDelete: _existing == null ? null : _delete,
      children: [
        EnumField(
          label: 'Category',
          values: MilestoneCategory.values,
          labelOf: (c) => c.label,
          value: _category,
          onChanged: _changeCategory,
        ),
        AppTextField(
          controller: _title,
          label: 'Title',
          validator: requiredText('Title'),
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
        if (_existing != null)
          EnumField(
            label: 'Status',
            values: MilestoneState.values,
            labelOf: (s) => switch (s) {
              MilestoneState.pending => 'Pending',
              MilestoneState.completed => 'Completed',
              MilestoneState.cancelled => 'Cancelled',
            },
            value: _state,
            onChanged: (s) => _state = s,
          ),
        ReminderField(
          // A new key makes the field show the defaults of the new category.
          key: _keepReminders ? null : ValueKey(_category),
          value: _reminders,
          hasTime: _time != null,
          onChanged: (reminders) {
            _reminders = reminders;
            _keepReminders = true;
          },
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
