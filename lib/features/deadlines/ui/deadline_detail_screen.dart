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
import '../../attachments/data/attachment_repository.dart';
import '../../attachments/ui/attachments_section.dart';
import '../../cards/domain/card_data.dart';
import '../../cards/ui/record_card.dart';
import '../../notes/data/note_repository.dart';
import '../../reminders/ui/reminders_section.dart';
import '../data/deadline_repository.dart';
import '../domain/deadline_enums.dart';
import 'deadlines_screen.dart';

class DeadlineDetailScreen extends ConsumerWidget {
  const DeadlineDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RecordLoader(
      value: ref.watch(deadlineProvider(id)),
      onRetry: () => ref.invalidate(deadlineProvider(id)),
      builder: (deadline) => _Details(deadline),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.deadline);

  final Deadline deadline;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(deadlineRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);
    final delete = await confirm(
      context,
      title: 'Delete deadline?',
      message:
          '"${deadline.title}" will be deleted with its reminders, notes and '
          'attachments. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!delete || !context.mounted) return;
    context.pop();
    await repository.delete(deadline.id);
    await attachments.cleanUp();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = RecordRef(RecordType.deadline, deadline.id);
    final notes = ref.watch(notesProvider(owner)).value ?? const [];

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
          RecordCard(CardData.deadline(deadline)),
          const SizedBox(height: Insets.md),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.expand_more),
                label: Text(deadline.status.label),
                tooltip: 'Change status',
                onPressed: () async {
                  final status = await chooseFrom(
                    context,
                    title: 'Status',
                    values: DeadlineStatus.values,
                    labelOf: (s) => s.label,
                    selected: deadline.status,
                  );
                  if (status != null) {
                    await ref
                        .read(deadlineRepositoryProvider)
                        .setStatus(deadline.id, status);
                  }
                },
              ),
              PriorityTag(deadline.priority),
            ],
          ),
          if (deadline.description != null) ...[
            const SizedBox(height: Insets.md),
            Text(deadline.description!),
          ],
          const SizedBox(height: Insets.md),
          InfoCard(
            rows: [
              InfoRow(
                Icons.flag_outlined,
                'Deadline',
                '${formatDateTime(deadline.date, deadline.time)} '
                    '(${formatRelative(deadline.date, ref.watch(todayProvider))})',
              ),
              InfoRow(
                Icons.check_circle_outline,
                'Completed',
                deadline.completedAt == null
                    ? null
                    : formatTimestamp(deadline.completedAt!),
              ),
              InfoRow(Icons.link, 'Link', deadline.link, isLink: true),
              InfoRow(Icons.notes, 'Notes', notes.firstOrNull?.body),
            ],
          ),
          RemindersSection(
            owner: owner,
            offBecause: deadline.status.isOpen
                ? null
                : 'the status is ${deadline.status.label}',
          ),
          AttachmentsSection(owner: owner),
        ],
      ),
    );
  }
}
