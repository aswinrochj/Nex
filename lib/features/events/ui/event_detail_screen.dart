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
import '../data/event_repository.dart';
import '../domain/event_enums.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RecordLoader(
      value: ref.watch(eventProvider(id)),
      onRetry: () => ref.invalidate(eventProvider(id)),
      builder: (event) => _Details(event),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.event);

  final Event event;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(eventRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);
    final delete = await confirm(
      context,
      title: 'Delete event?',
      message:
          '"${event.name}" will be deleted with its reminders, notes and '
          'attachments${event.recurrence == Recurrence.none ? '' : ', on all '
                    'dates'}. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!delete || !context.mounted) return;
    context.pop();
    await repository.delete(event.id);
    await attachments.cleanUp();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = RecordRef(RecordType.event, event.id);
    final today = ref.watch(todayProvider);
    final next = event.rule.nextOnOrAfter(today) ?? event.date;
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
          RecordCard(CardData.event(event, today)),
          const SizedBox(height: Insets.md),
          Align(
            alignment: Alignment.centerLeft,
            child: Tag(formatRelative(next, today), tone: TagTone.accent),
          ),
          if (event.description != null) ...[
            const SizedBox(height: Insets.md),
            Text(event.description!),
          ],
          const SizedBox(height: Insets.md),
          InfoCard(
            rows: [
              if (event.recurrence != Recurrence.none)
                InfoRow(
                  Icons.flag_outlined,
                  'First date',
                  formatDate(event.date),
                ),
              InfoRow(Icons.link, 'Link', event.link, isLink: true),
              InfoRow(Icons.notes, 'Notes', notes.firstOrNull?.body),
            ],
          ),
          RemindersSection(owner: owner),
          AttachmentsSection(owner: owner),
        ],
      ),
    );
  }
}
