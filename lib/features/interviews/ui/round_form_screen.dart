import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/record_loader.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/data/reminder_repository.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';
import '../../reminders/ui/reminder_field.dart';
import '../../settings/data/settings_repository.dart';
import '../data/interview_repository.dart';
import '../domain/interview_enums.dart';

typedef _Existing = ({
  InterviewRound round,
  List<ReminderSpec> reminders,
  String notes,
});

class RoundFormScreen extends ConsumerWidget {
  const RoundFormScreen.create({required String this.interviewId, super.key})
    : id = null;
  const RoundFormScreen.edit({required String this.id, super.key})
    : interviewId = null;

  final String? id;
  final String? interviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) return _Form(interviewId: interviewId!);
    return FormLoader<_Existing>(
      load: () async {
        final round = await ref
            .read(interviewRepositoryProvider)
            .findRound(id!);
        if (round == null) return null;
        final owner = RecordRef(RecordType.round, id!);
        return (
          round: round,
          reminders: await ref.read(reminderRepositoryProvider).read(owner),
          notes: await ref.read(noteRepositoryProvider).readSingle(owner),
        );
      },
      builder: (existing) =>
          _Form(interviewId: existing.round.interviewId, existing: existing),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.interviewId, this.existing});

  final String interviewId;
  final _Existing? existing;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _existing = widget.existing?.round;
  late final _title = TextEditingController(text: _existing?.title);
  late final _meetingUrl = TextEditingController(text: _existing?.meetingUrl);
  late final _venue = TextEditingController(text: _existing?.venue);
  late final _notes = TextEditingController(text: widget.existing?.notes);
  late var _kind = _existing?.kind ?? RoundKind.interview;
  late var _mode = _existing?.mode ?? InterviewMode.online;
  late var _state = _existing?.state ?? RoundState.scheduled;
  late var _outcome = _existing?.outcome ?? RoundOutcome.pending;
  late var _date = _existing?.date;
  late var _time = _existing?.time;
  late var _reminders =
      widget.existing?.reminders ??
      ref.read(settingsProvider).remindersFor(ReminderGroup.interview);

  @override
  void dispose() {
    _title.dispose();
    _meetingUrl.dispose();
    _venue.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() {
    final now = ref.read(clockProvider)();
    return ref
        .read(interviewRepositoryProvider)
        .saveRound(
          InterviewRound(
            id: _existing?.id ?? newId(),
            interviewId: widget.interviewId,
            title: _title.text.trim(),
            kind: _kind,
            date: _date!,
            time: _time,
            mode: _mode,
            meetingUrl: _mode == InterviewMode.online
                ? blankToNull(_meetingUrl.text)
                : null,
            venue: _mode == InterviewMode.inPerson
                ? blankToNull(_venue.text)
                : null,
            state: _state,
            outcome: _state == RoundState.completed
                ? _outcome
                : RoundOutcome.pending,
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
      title: 'Delete round?',
      message: 'Its reminders and notes are deleted too.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (delete) {
      await ref.read(interviewRepositoryProvider).deleteRound(_existing!.id);
    }
    return delete;
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: _existing == null ? 'New round' : 'Edit round',
      onSave: _save,
      onDelete: _existing == null ? null : _delete,
      children: [
        AppTextField(
          controller: _title,
          label: 'Round',
          hint: 'Technical interview, HR round…',
          validator: requiredText('Round'),
        ),
        EnumField(
          label: 'Type',
          values: RoundKind.values,
          labelOf: (k) => k.label,
          value: _kind,
          onChanged: (k) => _kind = k,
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
          label: 'Mode',
          values: InterviewMode.values,
          labelOf: (m) => m.label,
          value: _mode,
          onChanged: (m) => setState(() => _mode = m),
        ),
        if (_mode == InterviewMode.online)
          AppTextField(
            controller: _meetingUrl,
            label: 'Meeting link',
            keyboardType: TextInputType.url,
            validator: optionalUrl,
          ),
        if (_mode == InterviewMode.inPerson)
          AppTextField(controller: _venue, label: 'Venue'),
        EnumField(
          label: 'Status',
          values: RoundState.values,
          labelOf: (s) => s.label,
          value: _state,
          onChanged: (s) => setState(() => _state = s),
        ),
        if (_state == RoundState.completed)
          EnumField(
            label: 'Result',
            values: RoundOutcome.values,
            labelOf: (o) => o.label,
            value: _outcome,
            onChanged: (o) => _outcome = o,
          ),
        ReminderField(
          value: _reminders,
          hasTime: _time != null,
          onChanged: (reminders) => _reminders = reminders,
        ),
        AppTextField(controller: _notes, label: 'Notes', multiline: true),
      ],
    );
  }
}
