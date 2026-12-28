import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/database/app_database.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/record_loader.dart';
import '../../../core/widgets/section_header.dart';
import '../../attachments/data/attachment_repository.dart';
import '../../attachments/ui/attachments_section.dart';
import '../../cards/domain/card_data.dart';
import '../../cards/ui/record_card.dart';
import '../../notes/ui/notes_section.dart';
import '../../reminders/ui/reminders_section.dart';
import '../data/interview_repository.dart';
import '../domain/interview_enums.dart';
import '../domain/interview_views.dart';

class InterviewDetailScreen extends ConsumerWidget {
  const InterviewDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RecordLoader(
      value: ref.watch(interviewProvider(id)),
      onRetry: () => ref.invalidate(interviewProvider(id)),
      builder: (details) => _Details(details),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.details);

  final InterviewDetails details;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(interviewRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);
    final delete = await confirm(
      context,
      title: 'Delete application?',
      message:
          '"${details.interview.company}" will be deleted with its rounds, '
          'reminders, notes and attachments. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!delete || !context.mounted) return;
    context.pop();
    await repository.delete(details.interview.id);
    await attachments.cleanUp();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final i = details.interview;
    final owner = RecordRef(RecordType.interview, i.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.edit(owner)),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: PageBody(
        children: [
          RecordCard(CardData.interview(details, ref.watch(todayProvider))),
          const SizedBox(height: Insets.md),
          Wrap(
            spacing: Insets.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.expand_more),
                label: Text(i.status.label),
                tooltip: 'Change status',
                onPressed: () async {
                  final status = await chooseFrom(
                    context,
                    title: 'Status',
                    values: InterviewStatus.values,
                    labelOf: (s) => s.label,
                    selected: i.status,
                  );
                  if (status != null) {
                    await ref
                        .read(interviewRepositoryProvider)
                        .setStatus(i.id, status);
                  }
                },
              ),
            ],
          ),
          const SectionHeader('Rounds'),
          Card(
            child: Column(
              children: [
                for (final round in details.rounds) ...[
                  _RoundTile(round),
                  const Divider(),
                ],
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('Add round'),
                  onTap: () => context.push(Routes.newRound(i.id)),
                ),
              ],
            ),
          ),
          RemindersSection(
            owner: owner,
            offBecause: i.status == InterviewStatus.rejected
                ? 'the status is ${i.status.label}'
                : null,
          ),
          const SectionHeader('Details'),
          InfoCard(
            rows: [
              InfoRow(
                Icons.send_outlined,
                'Applied on',
                i.appliedOn == null ? null : formatDate(i.appliedOn!),
              ),
              InfoRow(
                Icons.reply_outlined,
                'Follow up on',
                i.followUpOn == null ? null : formatDate(i.followUpOn!),
              ),
              InfoRow(
                Icons.contact_mail_outlined,
                'Recruiter',
                i.recruiterContact,
              ),
              InfoRow(
                Icons.menu_book_outlined,
                'Preparation notes',
                i.preparationNotes,
              ),
            ],
          ),
          for (final kind in ChecklistKind.values)
            _Checklist(
              interviewId: i.id,
              kind: kind,
              items: [
                for (final item in details.checklist)
                  if (item.kind == kind) item,
              ],
            ),
          NotesSection(owner: owner),
          AttachmentsSection(owner: owner),
        ],
      ),
    );
  }
}

class _RoundTile extends StatelessWidget {
  const _RoundTile(this.round);

  final InterviewRound round;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch ((round.state, round.outcome)) {
      (RoundState.completed, RoundOutcome.passed) => (
        RoundOutcome.passed.label,
        TagTone.positive,
      ),
      (RoundState.completed, final outcome) => (outcome.label, TagTone.neutral),
      (RoundState.scheduled, _) => (RoundState.scheduled.label, TagTone.accent),
      (RoundState.cancelled, _) => (
        RoundState.cancelled.label,
        TagTone.neutral,
      ),
    };
    return ListTile(
      title: Text(round.title),
      subtitle: Text(
        [
          formatDateTime(round.date, round.time),
          round.venue ?? round.mode.label,
        ].join(' · '),
      ),
      leading: round.meetingUrl == null
          ? Icon(
              round.kind == RoundKind.assessment
                  ? Icons.quiz_outlined
                  : Icons.forum_outlined,
            )
          : IconButton(
              tooltip: 'Open meeting link',
              icon: const Icon(Icons.videocam_outlined),
              onPressed: () => openLink(context, round.meetingUrl!),
            ),
      trailing: Tag(label, tone: tone),
      onTap: () =>
          context.push(Routes.edit(RecordRef(RecordType.round, round.id))),
    );
  }
}

class _Checklist extends ConsumerWidget {
  const _Checklist({
    required this.interviewId,
    required this.kind,
    required this.items,
  });

  final String interviewId;
  final ChecklistKind kind;
  final List<ChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(interviewRepositoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(kind.label),
        Card(
          child: Column(
            children: [
              for (final item in items) ...[
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  value: item.isDone,
                  title: Text(item.label),
                  onChanged: (done) =>
                      repository.setChecklistItemDone(item.id, done: done!),
                  secondary: IconButton(
                    tooltip: 'Remove ${item.label}',
                    icon: const Icon(Icons.close),
                    onPressed: () => repository.deleteChecklistItem(item.id),
                  ),
                ),
                const Divider(),
              ],
              ListTile(
                leading: const Icon(Icons.add),
                title: Text(
                  kind == ChecklistKind.question
                      ? 'Add question'
                      : 'Add document',
                ),
                onTap: () async {
                  final label = await askForText(context, title: kind.label);
                  if (label != null) {
                    await repository.addChecklistItem(interviewId, kind, label);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
