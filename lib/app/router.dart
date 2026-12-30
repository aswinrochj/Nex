import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/domain/record_ref.dart';
import '../core/widgets/empty_state.dart';
import '../features/analytics/ui/analytics_screen.dart';
import '../features/calendar/ui/calendar_screen.dart';
import '../features/cards/ui/card_screen.dart';
import '../features/dashboard/ui/dashboard_screen.dart';
import '../features/deadlines/ui/deadline_detail_screen.dart';
import '../features/deadlines/ui/deadline_form_screen.dart';
import '../features/deadlines/ui/deadlines_screen.dart';
import '../features/events/domain/event_enums.dart';
import '../features/events/ui/alert_form_screen.dart';
import '../features/events/ui/alerts_screen.dart';
import '../features/events/ui/event_detail_screen.dart';
import '../features/events/ui/event_form_screen.dart';
import '../features/events/ui/events_screen.dart';
import '../features/interviews/ui/interview_detail_screen.dart';
import '../features/interviews/ui/interview_form_screen.dart';
import '../features/interviews/ui/interviews_screen.dart';
import '../features/interviews/ui/round_form_screen.dart';
import '../features/milestones/ui/milestone_form_screen.dart';
import '../features/money/ui/money_entry_screen.dart';
import '../features/money/ui/money_report_screen.dart';
import '../features/money/ui/money_screen.dart';
import '../features/money/ui/money_settings_screen.dart';
import '../features/opportunities/domain/opportunity_enums.dart';
import '../features/opportunities/ui/opportunities_screen.dart';
import '../features/opportunities/ui/opportunity_detail_screen.dart';
import '../features/opportunities/ui/opportunity_form_screen.dart';
import '../features/reminders/ui/upcoming_reminders_screen.dart';
import '../features/search/ui/search_screen.dart';
import '../features/settings/ui/backup_screen.dart';
import '../features/settings/ui/privacy_screen.dart';
import '../features/settings/ui/reminder_settings_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/smart_import/ui/import_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

export 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          _branch(Routes.home, const DashboardScreen()),
          _branch(Routes.opportunities, const OpportunitiesScreen()),
          _branch(Routes.calendar, const CalendarScreen()),
          _branch(Routes.events, const EventsScreen()),
          _branch(Routes.analytics, const AnalyticsScreen()),
        ],
      ),
      _page(Routes.interviews, (_) => const InterviewsScreen()),
      _page(Routes.deadlines, (_) => const DeadlinesScreen()),
      _page(Routes.search, (_) => const SearchScreen()),
      _page(Routes.smartImport, (_) => const ImportScreen()),
      _page(Routes.alerts, (_) => const AlertsScreen()),
      _page(Routes.newAlert, (_) => const AlertFormScreen()),
      _page(Routes.money, (_) => const MoneyScreen()),
      _page(Routes.moneyReport, (_) => const MoneyReportScreen()),
      _page(Routes.moneySettings, (_) => const MoneySettingsScreen()),
      _page(
        '/money/new',
        (state) => MoneyEntryScreen(
          isIncome: state.uri.queryParameters['income'] == 'true',
        ),
      ),
      _page('/money/entry/:id', (state) => MoneyEntryScreen(id: _id(state))),
      _page(Routes.settings, (_) => const SettingsScreen()),
      _page(Routes.upcomingReminders, (_) => const UpcomingRemindersScreen()),
      _page(Routes.reminderSettings, (_) => const ReminderSettingsScreen()),
      _page(Routes.backup, (_) => const BackupScreen()),
      _page(Routes.privacy, (_) => const PrivacyScreen()),

      // "new" comes before ":id", which would match it too.
      _page(
        '/opportunity/new',
        (state) => OpportunityFormScreen(
          category: _category(state, OpportunityCategory.values),
        ),
      ),
      _page(
        '/opportunity/:id',
        (state) => OpportunityDetailScreen(id: _id(state)),
      ),
      _page(
        '/opportunity/:id/edit',
        (state) => OpportunityFormScreen(id: _id(state)),
      ),
      _page(
        '/opportunity/:id/milestone',
        (state) => MilestoneFormScreen.create(opportunityId: _id(state)),
      ),
      _page(
        '/milestone/:id/edit',
        (state) => MilestoneFormScreen.edit(id: _id(state)),
      ),
      for (final type in [
        RecordType.opportunity,
        RecordType.interview,
        RecordType.event,
        RecordType.deadline,
      ])
        _page(
          '/${type.name}/:id/card',
          (state) => CardScreen(owner: RecordRef(type, _id(state))),
        ),
      _page(Routes.newInterview, (_) => const InterviewFormScreen()),
      _page('/interview/:id', (state) => InterviewDetailScreen(id: _id(state))),
      _page(
        '/interview/:id/edit',
        (state) => InterviewFormScreen(id: _id(state)),
      ),
      _page(
        '/interview/:id/round',
        (state) => RoundFormScreen.create(interviewId: _id(state)),
      ),
      _page('/round/:id/edit', (state) => RoundFormScreen.edit(id: _id(state))),
      _page(
        '/event/new',
        (state) =>
            EventFormScreen(category: _category(state, EventCategory.values)),
      ),
      _page('/event/:id', (state) => EventDetailScreen(id: _id(state))),
      _page('/event/:id/edit', (state) => EventFormScreen(id: _id(state))),
      _page(Routes.newDeadline, (_) => const DeadlineFormScreen()),
      _page('/deadline/:id', (state) => DeadlineDetailScreen(id: _id(state))),
      _page(
        '/deadline/:id/edit',
        (state) => DeadlineFormScreen(id: _id(state)),
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

GoRoute _page(String path, Widget Function(GoRouterState) build) =>
    GoRoute(path: path, builder: (context, state) => build(state));

String _id(GoRouterState state) => state.pathParameters['id']!;

T? _category<T extends Enum>(GoRouterState state, List<T> values) =>
    values.asNameMap()[state.uri.queryParameters['category']];

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.link_off,
        title: 'Page not found',
        message: 'This item may have been moved or deleted.',
        actionLabel: 'Go to Home',
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}
