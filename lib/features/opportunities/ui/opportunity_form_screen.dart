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
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../../settings/data/settings_repository.dart';
import '../data/opportunity_repository.dart';
import '../domain/opportunity_enums.dart';
import '../domain/opportunity_views.dart';

typedef _Existing = ({
  OpportunityDetails details,
  List<ReminderSpec> custom,

  /// Null if there is no registration deadline yet.
  List<ReminderSpec>? beforeDeadline,
});

class OpportunityFormScreen extends ConsumerWidget {
  const OpportunityFormScreen({this.id, this.category, super.key});

  /// Null for a new opportunity.
  final String? id;
  final OpportunityCategory? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return _Form(category: category);
    return FormLoader<_Existing>(
      load: () async {
        final details = await ref.read(opportunityRepositoryProvider).find(id!);
        if (details == null) return null;
        final reminders = ref.read(reminderRepositoryProvider);
        final deadline = details.registrationDeadline;
        return (
          details: details,
          custom: await reminders.read(RecordRef(RecordType.opportunity, id!)),
          beforeDeadline: deadline == null
              ? null
              : [
                  for (final spec in await reminders.read(
                    RecordRef(RecordType.milestone, deadline.id),
                  ))
                    if (!spec.isCustom) spec,
                ],
        );
      },
      builder: (existing) => _Form(existing: existing),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({this.existing, this.category});

  final _Existing? existing;
  final OpportunityCategory? category;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _details = widget.existing?.details;
  late final _existing = _details?.opportunity;
  late final _name = TextEditingController(text: _existing?.name);
  late final _organizer = TextEditingController(text: _existing?.organizer);
  late final _description = TextEditingController(text: _existing?.description);
  late final _registrationUrl = TextEditingController(
    text: _existing?.registrationUrl,
  );
  late final _websiteUrl = TextEditingController(text: _existing?.websiteUrl);
  late final _teamName = TextEditingController(text: _existing?.teamName);
  late final _teamMembers = TextEditingController(
    text: _details?.teamMembers.map((m) => m.name).join('\n'),
  );
  late final _projectTitle = TextEditingController(
    text: _existing?.projectTitle,
  );
  late final _projectDescription = TextEditingController(
    text: _existing?.projectDescription,
  );
  late var _category =
      _existing?.category ?? widget.category ?? OpportunityCategory.hackathon;
  late var _status = _existing?.status ?? OpportunityStatus.interested;
  late var _participation =
      _existing?.participationType ?? ParticipationType.individual;
  late var _registeredOn = _existing?.registeredOn;
  late var _deadline = _details?.registrationDeadline?.date;
  late var _reminders = [
    ...?widget.existing?.custom,
    ...widget.existing?.beforeDeadline ??
        ref
            .read(settingsProvider)
            .remindersFor(ReminderGroup.opportunityDeadline),
  ];

  @override
  void dispose() {
    for (final controller in [
      _name,
      _organizer,
      _description,
      _registrationUrl,
      _websiteUrl,
      _teamName,
      _teamMembers,
      _projectTitle,
      _projectDescription,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    final isTeam = _participation == ParticipationType.team;
    return ref
        .read(opportunityRepositoryProvider)
        .save(
          Opportunity(
            id: _existing?.id ?? newId(),
            name: _name.text.trim(),
            organizer: blankToNull(_organizer.text),
            category: _category,
            description: blankToNull(_description.text),
            registrationUrl: blankToNull(_registrationUrl.text),
            websiteUrl: blankToNull(_websiteUrl.text),
            registeredOn: _registeredOn,
            participationType: _participation,
            teamName: isTeam ? blankToNull(_teamName.text) : null,
            projectTitle: blankToNull(_projectTitle.text),
            projectDescription: blankToNull(_projectDescription.text),
            status: _status,
            createdAt: _existing?.createdAt ?? now,
            updatedAt: now,
          ),
          teamMembers: isTeam ? _teamMembers.text.split('\n') : const [],
          registrationDeadline: _deadline,
          reminders: _reminders,
        );
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: _existing == null ? 'New opportunity' : 'Edit opportunity',
      onSave: _save,
      children: [
        AppTextField(
          controller: _name,
          label: 'Name',
          validator: requiredText('Name'),
        ),
        EnumField(
          label: 'Category',
          values: OpportunityCategory.values,
          labelOf: (c) => c.label,
          value: _category,
          onChanged: (c) => _category = c,
        ),
        AppTextField(controller: _organizer, label: 'Organizer'),
        EnumField(
          label: 'Status',
          values: OpportunityStatus.values,
          labelOf: (s) => s.label,
          value: _status,
          onChanged: (s) => _status = s,
        ),
        DateField(
          label: 'Registration deadline',
          value: _deadline,
          onChanged: (date) => setState(() => _deadline = date),
        ),
        ReminderField(
          value: _reminders,
          // The deadline is a day without a time.
          kinds: const [ReminderKind.daysBefore, ReminderKind.absolute],
          hasDate: _deadline != null,
          onChanged: (reminders) => _reminders = reminders,
        ),
        DateField(
          label: 'Registered on',
          value: _registeredOn,
          onChanged: (date) => _registeredOn = date,
        ),
        AppTextField(
          controller: _registrationUrl,
          label: 'Registration link',
          keyboardType: TextInputType.url,
          validator: optionalUrl,
        ),
        AppTextField(
          controller: _websiteUrl,
          label: 'Official website',
          keyboardType: TextInputType.url,
          validator: optionalUrl,
        ),
        AppTextField(
          controller: _description,
          label: 'Description',
          multiline: true,
        ),
        EnumField(
          label: 'Participation',
          values: ParticipationType.values,
          labelOf: (p) => p.label,
          value: _participation,
          onChanged: (p) => setState(() => _participation = p),
        ),
        if (_participation == ParticipationType.team) ...[
          AppTextField(controller: _teamName, label: 'Team name'),
          AppTextField(
            controller: _teamMembers,
            label: 'Team members, one per line',
            multiline: true,
          ),
        ],
        AppTextField(controller: _projectTitle, label: 'Project title'),
        AppTextField(
          controller: _projectDescription,
          label: 'Project description',
          multiline: true,
        ),
      ],
    );
  }
}
