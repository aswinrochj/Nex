import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/money/ui/balance_dialog.dart';
import 'constants/layout.dart';

typedef _Destination = ({String label, IconData icon, IconData selectedIcon});

/// Hosts the five primary tabs: a bottom bar on phones, a side rail on wider
/// windows. Each tab keeps its own navigation stack and scroll position.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  // Order must match the branches in router.dart.
  static const List<_Destination> _destinations = [
    (label: 'Home', icon: Icons.home_outlined, selectedIcon: Icons.home),
    (
      label: 'Opportunities',
      icon: Icons.emoji_events_outlined,
      selectedIcon: Icons.emoji_events,
    ),
    (
      label: 'Calendar',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
    ),
    (
      label: 'Events',
      icon: Icons.celebration_outlined,
      selectedIcon: Icons.celebration,
    ),
    (
      label: 'Analytics',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights,
    ),
  ];

  /// Tapping the active tab returns it to its root screen.
  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) =>
      BalanceQuestion(child: _layout(context));

  Widget _layout(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < Breakpoints.rail) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final d in _destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              scrollable: true,
              labelType: NavigationRailLabelType.all,
              selectedIndex: shell.currentIndex,
              onDestinationSelected: _select,
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: shell),
        ],
      ),
    );
  }
}
