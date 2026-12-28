import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/domain/record_ref.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/detail_widgets.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/record_loader.dart';
import '../../../core/widgets/section_header.dart';
import '../../attachments/data/attachment_repository.dart';
import '../../attachments/ui/attachments_section.dart';
import '../../cards/domain/card_data.dart';
import '../../cards/ui/record_card.dart';
import '../../milestones/ui/milestone_timeline.dart';
import '../../notes/ui/notes_section.dart';
import '../../reminders/ui/reminders_section.dart';
import '../data/opportunity_repository.dart';
import '../domain/opportunity_enums.dart';
import '../domain/opportunity_views.dart';
import '../providers/opportunity_providers.dart';

enum _Action { duplicate, delete }

class OpportunityDetailScreen extends ConsumerWidget {
  const OpportunityDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RecordLoader(
      value: ref.watch(opportunityProvider(id)),
      onRetry: () => ref.invalidate(opportunityProvider(id)),
      builder: (details) => _Details(details),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.details);

  final OpportunityDetails details;

  Future<void> _run(BuildContext context, WidgetRef ref, _Action action) async {
    final repository = ref.read(opportunityRepositoryProvider);
    final attachments = ref.read(attachmentRepositoryProvider);
    final opportunity = details.opportunity;
    switch (action) {
      case _Action.duplicate:
        final copy = await repository.duplicate(opportunity.id);
        if (!context.mounted) return;
        showMessage(context, 'Duplicated. Attachments were not copied.');
        context.pushReplacement(
          Routes.record(RecordRef(RecordType.opportunity, copy)),
        );
      case _Action.delete:
        final delete = await confirm(
          context,
          title: 'Delete opportunity?',
          message:
              '"${opportunity.name}" will be deleted with its milestones, '
              'reminders, notes and attachments. This cannot be undone.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (!delete || !context.mounted) return;
        context.pop();
        await repository.delete(opportunity.id);
        await attachments.cleanUp();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = details.opportunity;
    final owner = RecordRef(RecordType.opportunity, o.id);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.edit(owner)),
          ),
          PopupMenuButton<_Action>(
            onSelected: (action) => _run(context, ref, action),
            itemBuilder: (context) => const [
              PopupMenuItem(value: _Action.duplicate, child: Text('Duplicate')),
              PopupMenuItem(value: _Action.delete, child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: PageBody(
        children: [
          RecordCard(CardData.opportunity(details, ref.watch(todayProvider))),
          const SizedBox(height: Insets.md),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.expand_more),
                label: Text(o.status.label),
                tooltip: 'Change status',
                onPressed: () async {
                  final status = await chooseFrom(
                    context,
                    title: 'Status',
                    values: OpportunityStatus.values,
                    labelOf: (s) => s.label,
                    selected: o.status,
                  );
                  if (status != null) {
                    await ref
                        .read(opportunityRepositoryProvider)
                        .setStatus(o.id, status);
                  }
                },
              ),
            ],
          ),
          if (o.description != null) ...[
            const SizedBox(height: Insets.md),
            Text(o.description!),
          ],
          const SectionHeader('Timeline'),
          MilestoneTimeline(
            opportunityId: o.id,
            milestones: details.milestones,
          ),
          RemindersSection(
            owner: owner,
            offBecause: o.status.isAbandoned
                ? 'the status is ${o.status.label}'
                : null,
          ),
          const SectionHeader('Details'),
          InfoCard(
            rows: [
              InfoRow(
                Icons.link,
                'Registration',
                o.registrationUrl,
                isLink: true,
              ),
              InfoRow(
                Icons.public,
                'Official website',
                o.websiteUrl,
                isLink: true,
              ),
              InfoRow(
                Icons.how_to_reg_outlined,
                'Registered on',
                o.registeredOn == null ? null : formatDate(o.registeredOn!),
              ),
              InfoRow(
                Icons.person_outline,
                'Participation',
                o.participationType.label,
              ),
              InfoRow(Icons.groups_outlined, 'Team', o.teamName),
              InfoRow(
                Icons.badge_outlined,
                'Team members',
                details.teamMembers.map((m) => m.name).join(', '),
              ),
              InfoRow(Icons.lightbulb_outline, 'Project', o.projectTitle),
              InfoRow(Icons.notes, 'Project description', o.projectDescription),
            ],
          ),
          NotesSection(owner: owner),
          AttachmentsSection(owner: owner),
        ],
      ),
    );
  }
}
