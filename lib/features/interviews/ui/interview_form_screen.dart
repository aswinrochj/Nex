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
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../data/interview_repository.dart';
import '../domain/interview_enums.dart';

typedef _Existing = ({Interview interview, List<ReminderSpec> reminders});

class InterviewFormScreen extends ConsumerWidget {
  const InterviewFormScreen({this.id, super.key});

  /// Null for a new application.
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return const _Form();
    return FormLoader<_Existing>(
      load: () async {
        final interview = await ref.read(interviewRepositoryProvider).find(id!);
        if (interview == null) return null;
        final reminders = await ref
            .read(reminderRepositoryProvider)
            .read(RecordRef(RecordType.interview, id!));
        return (
          interview: interview,
          reminders: [
            for (final spec in reminders)
              if (spec.isCustom) spec,
          ],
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
  late final _existing = widget.existing?.interview;
  late final _company = TextEditingController(text: _existing?.company);
  late final _jobTitle = TextEditingController(text: _existing?.jobTitle);
  late final _recruiter = TextEditingController(
    text: _existing?.recruiterContact,
  );
  late final _preparation = TextEditingController(
    text: _existing?.preparationNotes,
  );
  late var _jobType = _existing?.jobType ?? JobType.fullTime;
  late var _status = _existing?.status ?? InterviewStatus.applied;
  late var _appliedOn = _existing?.appliedOn;
  late var _followUpOn = _existing?.followUpOn;
  late var _reminders = widget.existing?.reminders ?? const <ReminderSpec>[];

  @override
  void dispose() {
    _company.dispose();
    _jobTitle.dispose();
    _recruiter.dispose();
    _preparation.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    return ref
        .read(interviewRepositoryProvider)
        .save(
          Interview(
            id: _existing?.id ?? newId(),
            company: _company.text.trim(),
            jobTitle: _jobTitle.text.trim(),
            jobType: _jobType,
            appliedOn: _appliedOn,
            status: _status,
            recruiterContact: blankToNull(_recruiter.text),
            preparationNotes: blankToNull(_preparation.text),
            followUpOn: _followUpOn,
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
          customReminders: _reminders,
        );
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: _existing == null ? 'New interview' : 'Edit interview',
      onSave: _save,
      children: [
        AppTextField(
          controller: _company,
          label: 'Company',
          validator: requiredText('Company'),
        ),
        AppTextField(
          controller: _jobTitle,
          label: 'Job title',
          validator: requiredText('Job title'),
        ),
        EnumField(
          label: 'Job type',
          values: JobType.values,
          labelOf: (t) => t.label,
          value: _jobType,
          onChanged: (t) => _jobType = t,
        ),
        EnumField(
          label: 'Status',
          values: InterviewStatus.values,
          labelOf: (s) => s.label,
          value: _status,
          onChanged: (s) => _status = s,
        ),
        DateField(
          label: 'Applied on',
          value: _appliedOn,
          onChanged: (date) => _appliedOn = date,
        ),
        DateField(
          label: 'Follow up on',
          value: _followUpOn,
          onChanged: (date) => _followUpOn = date,
        ),
        ReminderField(
          value: _reminders,
          kinds: const [ReminderKind.absolute],
          onChanged: (reminders) => _reminders = reminders,
        ),
        AppTextField(controller: _recruiter, label: 'Recruiter contact'),
        AppTextField(
          controller: _preparation,
          label: 'Preparation notes',
          multiline: true,
        ),
        const Text(
          'Interview dates, links and venues belong to rounds. Add them after '
          'saving.',
        ),
      ],
    );
  }
}
