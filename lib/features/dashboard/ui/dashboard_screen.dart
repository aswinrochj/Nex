import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_scheduler.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../agenda/data/agenda_repository.dart';
import '../../agenda/domain/agenda_item.dart';
import '../../agenda/ui/agenda_tile.dart';
import '../../deadlines/data/deadline_repository.dart';
import '../../money/ui/money_card.dart';
import '../../opportunities/providers/opportunity_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/dashboard_agenda.dart';
import '../domain/greeting.dart';
import 'quick_actions.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(currentTimeProvider);
    final today = ref.watch(todayProvider);
    final theme = Theme.of(context);
    final opportunities = ref.watch(opportunitiesProvider).value;
    final deadlines = ref.watch(deadlinesProvider).value;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                greetingFor(now, name: ref.watch(settingsProvider).userName),
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              formatLongDate(today),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push(Routes.search),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
          const SizedBox(width: Insets.xs),
        ],
      ),
      body: AsyncValueView(
        value: ref.watch(dashboardAgendaProvider),
        onRetry: () => ref.invalidate(dashboardAgendaProvider),
        builder: (items) {
          final agenda = DashboardAgenda.from(items, now);
          return PageBody(
            children: [
              const _NotificationPrompt(),
              if (agenda.next case final next?)
                _NextUp(next)
              else
                const Card(
                  child: EmptyState(
                    icon: Icons.event_available_outlined,
                    title: 'Nothing scheduled',
                    message:
                        'Your next deadline, interview or event will appear '
                        'here.',
                  ),
                ),
              const SizedBox(height: Insets.md),
              _Totals([
                (
                  value: opportunities
                      ?.where((o) => o.opportunity.status.isActive)
                      .length,
                  label: 'Active opportunities',
                  onTap: () => context.go(Routes.opportunities),
                ),
                (
                  value: agenda.deadlinesThisWeek,
                  label: 'Due in 7 days',
                  onTap: () => context.go(Routes.calendar),
                ),
                (
                  value: deadlines?.where((d) => d.status.isOpen).length,
                  label: 'Pending tasks',
                  onTap: () => context.push(Routes.deadlines),
                ),
              ]),
              const SizedBox(height: Insets.md),
              const MoneyCard(),
              const SectionHeader('Quick add'),
              QuickActions(onSelected: (action) => context.push(action.route)),
              const SizedBox(height: Insets.sm),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.content_paste_go,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Smart Import'),
                      subtitle: const Text(
                        'Paste a text to fill in the details',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.smartImport),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.event_repeat,
                        color: theme.colorScheme.primary,
                      ),
                      title: const Text('Daily and weekly alerts'),
                      subtitle: const Text(
                        'For contests on the same days every week',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.alerts),
                    ),
                  ],
                ),
              ),
              _section('Overdue', agenda.overdue),
              _section('Also today', agenda.today),
              _section('Next interview', [?agenda.nextInterview]),
              _section('Upcoming deadlines', agenda.deadlines),
              _section('Upcoming announcements', agenda.announcements),
              _section('Coming up', agenda.comingUp),
              _section('Recently completed', agenda.recentlyCompleted),
              const SectionHeader('Trackers'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.work_outline),
                      title: const Text('Interviews'),
                      subtitle: const Text(
                        'Applications, rounds and preparation',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.interviews),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: const Text('Deadlines'),
                      subtitle: const Text('Assignments, exams and renewals'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.deadlines),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.notifications_none),
                      title: const Text('Reminders'),
                      subtitle: const Text('Every alert and when it arrives'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.upcomingReminders),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _section(String title, List<AgendaItem> items) => items.isEmpty
      ? const SizedBox.shrink()
      : Consumer(
          builder: (context, ref, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title),
              AgendaCard(items, today: ref.watch(todayProvider)),
            ],
          ),
        );
}

/// The most important thing: whatever happens next.
class _NextUp extends ConsumerWidget {
  const _NextUp(this.item);

  final AgendaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = scheme.onPrimaryContainer;
    return Card(
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: () => context.push(Routes.record(item.opens)),
        child: Padding(
          padding: const EdgeInsets.all(Insets.md),
          child: Row(
            spacing: Insets.md,
            children: [
              Icon(item.kind.icon, color: ink, size: 32),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Next up',
                      style: theme.textTheme.labelLarge?.copyWith(color: ink),
                    ),
                    Text(
                      item.title,
                      style: theme.textTheme.titleLarge?.copyWith(color: ink),
                    ),
                    Text(item.context, style: TextStyle(color: ink)),
                    Text(
                      [
                        formatRelative(item.date, ref.watch(todayProvider)),
                        if (item.time != null) formatTime(item.time!),
                      ].join(', '),
                      style: theme.textTheme.titleMedium?.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Total = ({int? value, String label, VoidCallback onTap});

class _Totals extends StatelessWidget {
  const _Totals(this.totals);

  final List<_Total> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Insets.sm,
        children: [
          for (final total in totals)
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: total.onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(Insets.sm + Insets.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${total.value ?? '–'}',
                          style: theme.textTheme.headlineSmall,
                        ),
                        Text(total.label, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Explains why notifications are needed, once there are reminders that
/// cannot be shown without them.
class _NotificationPrompt extends ConsumerWidget {
  const _NotificationPrompt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(schedulerStatusProvider);
    if (status.scheduled == 0 || (status.access?.notifications ?? true)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Insets.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Insets.sm,
            children: [
              Text(
                'Reminders are off',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'You have ${plural(status.scheduled, 'reminder')} set. Allow '
                'notifications so that they can reach you.',
              ),
              FilledButton(
                onPressed: () async {
                  await ref
                      .read(notificationGatewayProvider)
                      .requestNotifications();
                  await ref.read(schedulerStatusProvider.notifier).sync();
                },
                child: const Text('Allow notifications'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
