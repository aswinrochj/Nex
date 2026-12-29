import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utilities/validators.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/section_header.dart';
import '../../events/domain/event_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';
import '../data/import_repository.dart';
import '../domain/extracted_details.dart';
import '../domain/import_draft.dart';

/// A date while it is being checked.
class _DateEntry {
  _DateEntry.found(FoundDate found)
    : kind = found.kind,
      title = TextEditingController(text: found.title),
      date = found.date,
      endDate = found.endDate,
      time = found.time,
      endTime = found.endTime,
      source = found.source,
      doubt = found.doubt;

  _DateEntry.empty(this.kind) : title = TextEditingController(text: kind.label);

  final key = UniqueKey();
  final TextEditingController title;
  DateKind kind;
  LocalDate? date;
  LocalDate? endDate;
  LocalTime? time;
  LocalTime? endTime;
  String? source;
  String? doubt;
}

/// Shows what was found in a text. The user corrects it and decides whether
/// to save it.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.details, required this.onSaved, super.key});

  final ExtractedDetails details;
  final ValueChanged<RecordRef> onSaved;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late final _found = widget.details;
  late final _name = TextEditingController(text: _found.name?.value);
  late final _organizer = TextEditingController(text: _found.organizer?.value);
  late final _location = TextEditingController(text: _found.location?.value);
  late final _registrationUrl = TextEditingController(
    text: _found.registrationUrl,
  );
  late final _websiteUrl = TextEditingController(text: _found.websiteUrl);
  late final _details = TextEditingController(
    text: [
      ..._found.support,
      if (_found.eligibility != null) 'Eligibility: ${_found.eligibility}',
      if (_found.teamSize != null) 'Team size: ${_found.teamSize}',
      if (_found.topics.isNotEmpty) 'Topics: ${_found.topics.join(', ')}',
      if (_found.contacts.isNotEmpty) 'Contact: ${_found.contacts.join(', ')}',
    ].join('\n'),
  );
  late var _type = _found.looksLikeOpportunity
      ? RecordType.opportunity
      : RecordType.event;
  late var _category = _found.category?.value ?? OpportunityCategory.other;
  late var _eventCategory = _found.eventCategory;
  late final _dates = [for (final date in _found.dates) _DateEntry.found(date)];
  final _removed = <_DateEntry>[];
  var _keepText = true;
  var _duplicates = const <PossibleDuplicate>[];

  bool get _isEvent => _type == RecordType.event;

  /// An event has one date.
  _DateEntry? get _mainDate =>
      _dates.where((d) => d.kind == DateKind.event).firstOrNull ??
      _dates.firstOrNull;

  @override
  void initState() {
    super.initState();
    if (_isEvent) _needDate();
    _findDuplicates();
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _organizer,
      _location,
      _registrationUrl,
      _websiteUrl,
      _details,
      for (final entry in [..._dates, ..._removed]) entry.title,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _needDate() {
    if (_dates.isEmpty) _dates.add(_DateEntry.empty(DateKind.event));
  }

  Future<void> _findDuplicates() async {
    final found = await ref
        .read(importRepositoryProvider)
        .findDuplicates(_draft());
    if (mounted) setState(() => _duplicates = found);
  }

  ImportDraft _draft() => ImportDraft(
    type: _type,
    name: _name.text.trim(),
    organizer: blankToNull(_organizer.text),
    category: _category,
    eventCategory: _eventCategory,
    location: blankToNull(_location.text),
    registrationUrl: blankToNull(_registrationUrl.text),
    websiteUrl: blankToNull(_websiteUrl.text),
    details: blankToNull(_details.text),
    isTeam: _found.isTeam,
    originalText: _keepText ? _found.originalText : null,
    dates: [
      for (final entry in _dates)
        if (entry.date case final date?)
          DraftDate(
            kind: entry.kind,
            title: blankToNull(entry.title.text) ?? entry.kind.label,
            date: date,
            endDate: entry.kind == DateKind.event ? entry.endDate : null,
            time: entry.time,
            endTime: entry.time != null && entry.kind == DateKind.event
                ? entry.endTime
                : null,
          ),
    ],
  );

  Future<void> _save() async {
    final imports = ref.read(importRepositoryProvider);
    final draft = _draft();
    final duplicates = await imports.findDuplicates(draft);
    if (duplicates.isEmpty) {
      return widget.onSaved(await imports.saveNew(draft));
    }
    if (!mounted) return;
    setState(() => _duplicates = duplicates);
    final likely =
        duplicates.where((d) => d.ref.type == _type).firstOrNull ??
        duplicates.first;
    final choice = await _askAboutDuplicate(
      context,
      likely,
      canAdd: likely.ref.type == _type,
    );
    switch (choice) {
      case _Choice.addToExisting:
        widget.onSaved(await imports.addTo(likely.ref.id, draft));
      case _Choice.saveSeparately:
        widget.onSaved(await imports.saveNew(draft));
      case null:
        throw const AppException('Not saved. Your entries are still here.');
    }
  }

  @override
  Widget build(BuildContext context) {
    const missing = 'Not found in the text.';
    final toCheck = [
      _found.name?.doubt,
      _found.organizer?.doubt,
      _found.location?.doubt,
      if (!_isEvent) _found.category?.doubt,
      for (final entry in _isEvent ? [?_mainDate] : _dates) entry.doubt,
    ].nonNulls.length;

    return FormScaffold(
      title: 'Check the details',
      onSave: _save,
      children: [
        Text(
          toCheck == 0
              ? 'Compare this with the text before you save it.'
              : 'Compare this with the text before you save it. The marked '
                    'fields need a closer look.',
        ),
        if (_duplicates.isNotEmpty) _DuplicateCard(_duplicates),
        SegmentedButton<RecordType>(
          segments: const [
            ButtonSegment(
              value: RecordType.opportunity,
              label: Text('Opportunity'),
            ),
            ButtonSegment(value: RecordType.event, label: Text('Event')),
          ],
          selected: {_type},
          onSelectionChanged: (selection) => setState(() {
            _type = selection.single;
            if (_isEvent) _needDate();
          }),
        ),
        _Checked(
          note: _found.name == null ? missing : _found.name!.doubt,
          isDoubt: _found.name != null,
          child: AppTextField(
            controller: _name,
            label: 'Name',
            validator: requiredText('Name'),
          ),
        ),
        if (_isEvent)
          EnumField(
            key: const ValueKey('event category'),
            label: 'Category',
            values: EventCategory.values,
            labelOf: (c) => c.label,
            value: _eventCategory,
            onChanged: (c) => _eventCategory = c,
          )
        else
          _Checked(
            note: _found.category == null ? missing : _found.category!.doubt,
            isDoubt: _found.category != null,
            child: EnumField(
              key: const ValueKey('opportunity category'),
              label: 'Category',
              values: OpportunityCategory.values,
              labelOf: (c) => c.label,
              value: _category,
              onChanged: (c) => _category = c,
            ),
          ),
        _Checked(
          note: _found.organizer == null ? missing : _found.organizer!.doubt,
          isDoubt: _found.organizer != null,
          child: AppTextField(controller: _organizer, label: 'Organizer'),
        ),
        _Checked(
          note: _found.location == null ? missing : _found.location!.doubt,
          isDoubt: _found.location != null,
          child: AppTextField(controller: _location, label: 'Location'),
        ),
        SectionHeader(_isEvent ? 'Date' : 'Dates'),
        if (_isEvent) ...[
          if (_mainDate case final entry?) _dateCard(entry),
          if (_dates.length > 1)
            const Text(
              'An event has one date. The other dates are added to its '
              'details.',
            ),
        ] else ...[
          if (_dates.isEmpty) const Text('No dates were found in the text.'),
          for (final entry in _dates) _dateCard(entry),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(
                () => _dates.add(_DateEntry.empty(DateKind.registration)),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add a date'),
            ),
          ),
        ],
        const SectionHeader('Links and details'),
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
        _Checked(
          note:
              'Fees, prizes and support are listed only if the text mentions '
              'them.',
          child: AppTextField(
            controller: _details,
            label: 'Details',
            multiline: true,
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Keep the original text'),
          subtitle: const Text('Saved as a note, so you can look it up later'),
          value: _keepText,
          onChanged: (value) => setState(() => _keepText = value),
        ),
      ],
    );
  }

  Widget _dateCard(_DateEntry entry) {
    final hasEnd = _isEvent || entry.kind == DateKind.event;
    return Card(
      key: entry.key,
      child: Padding(
        padding: const EdgeInsets.all(Insets.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Insets.md,
          children: [
            if (!_isEvent) ...[
              Row(
                spacing: Insets.sm,
                children: [
                  Expanded(
                    child: EnumField(
                      label: 'What it is for',
                      values: DateKind.values,
                      labelOf: (k) => k.label,
                      value: entry.kind,
                      onChanged: (kind) => setState(() {
                        entry
                          ..kind = kind
                          ..title.text = kind.label;
                      }),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove this date',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() {
                      _dates.remove(entry);
                      // Its text field is still on screen until the rebuild.
                      _removed.add(entry);
                    }),
                  ),
                ],
              ),
              if (entry.title.text != entry.kind.label ||
                  entry.kind == DateKind.other)
                AppTextField(controller: entry.title, label: 'Title'),
            ],
            _Checked(
              note: entry.doubt,
              isDoubt: true,
              child: DateField(
                label: hasEnd ? 'First day' : 'Date',
                value: entry.date,
                isRequired: true,
                onChanged: (date) => setState(() {
                  entry
                    ..date = date
                    ..doubt = null;
                }),
              ),
            ),
            if (hasEnd)
              DateField(
                label: 'Last day (optional)',
                value: entry.endDate,
                validator: (end) =>
                    end != null && entry.date != null && end < entry.date!
                    ? 'Must not be before the first day'
                    : null,
                onChanged: (date) => entry.endDate = date,
              ),
            TimeField(
              label: 'Time (optional)',
              value: entry.time,
              onChanged: (time) => setState(() => entry.time = time),
            ),
            if (hasEnd && entry.time != null)
              TimeField(
                label: 'End time (optional)',
                value: entry.endTime,
                validator: (end) =>
                    end != null && end.compareTo(entry.time!) <= 0
                    ? 'Must be after the start time'
                    : null,
                onChanged: (time) => entry.endTime = time,
              ),
            if (entry.source case final source?)
              Text(
                'In the text: "$source"',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A field with a remark below it. Doubts stand out, and not by colour alone.
class _Checked extends StatelessWidget {
  const _Checked({required this.child, this.note, this.isDoubt = false});

  final Widget child;
  final String? note;
  final bool isDoubt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDoubt
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        child,
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.xs, left: Insets.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Insets.xs,
              children: [
                if (isDoubt) Icon(Icons.help_outline, size: 18, color: color),
                Expanded(
                  child: Text(
                    note!,
                    style: theme.textTheme.bodySmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DuplicateCard extends StatelessWidget {
  const _DuplicateCard(this.duplicates);

  final List<PossibleDuplicate> duplicates;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.copy_all, color: scheme.onPrimaryContainer),
            title: const Text('You may already have this'),
            textColor: scheme.onPrimaryContainer,
          ),
          for (final duplicate in duplicates.take(3))
            ListTile(
              title: Text(duplicate.name),
              subtitle: Text(duplicate.reasons.join(', ')),
              textColor: scheme.onPrimaryContainer,
              iconColor: scheme.onPrimaryContainer,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.record(duplicate.ref)),
            ),
        ],
      ),
    );
  }
}

enum _Choice { addToExisting, saveSeparately }

Future<_Choice?> _askAboutDuplicate(
  BuildContext context,
  PossibleDuplicate duplicate, {
  required bool canAdd,
}) => showDialog<_Choice>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Is this already saved?'),
    content: Text(
      'You have "${duplicate.name}" (${duplicate.reasons.join(', ')}).'
      '${canAdd ? '\n\nAdding to it fills its empty fields and adds the new '
                'dates. Nothing in it is changed.' : ''}',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, _Choice.saveSeparately),
        child: const Text('Save separately'),
      ),
      if (canAdd)
        FilledButton(
          onPressed: () => Navigator.pop(context, _Choice.addToExisting),
          child: const Text('Add to it'),
        ),
    ],
  ),
);
