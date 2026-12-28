import 'package:flutter/material.dart';

import '../../../app/constants/layout.dart';
import '../../../app/routes.dart';
import '../../events/domain/event_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';

enum QuickAction {
  hackathon('Hackathon', Icons.code),
  internship('Internship', Icons.school_outlined),
  interview('Interview', Icons.work_outline),
  birthday('Birthday', Icons.cake_outlined),
  event('Event', Icons.celebration_outlined),
  deadline('Deadline', Icons.flag_outlined);

  const QuickAction(this._noun, this.icon);

  final String _noun;
  final IconData icon;

  String get label => 'Add $_noun';

  String get route => switch (this) {
    hackathon => Routes.newOpportunity(OpportunityCategory.hackathon.name),
    internship => Routes.newOpportunity(OpportunityCategory.internship.name),
    interview => Routes.newInterview,
    birthday => Routes.newEvent(EventCategory.birthday.name),
    event => Routes.newEvent(),
    deadline => Routes.newDeadline,
  };
}

class QuickActions extends StatelessWidget {
  const QuickActions({required this.onSelected, super.key});

  final ValueChanged<QuickAction> onSelected;

  static const _columns = 3;

  @override
  Widget build(BuildContext context) {
    const actions = QuickAction.values;
    return Column(
      spacing: Insets.sm,
      children: [
        for (var i = 0; i < actions.length; i += _columns)
          // Tiles in a row share the height of the tallest, so large text
          // sizes wrap instead of overflowing.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Insets.sm,
              children: [
                for (final action in actions.skip(i).take(_columns))
                  Expanded(
                    child: _QuickActionTile(
                      action: action,
                      onTap: () => onSelected(action),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action, required this.onTap});

  final QuickAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: Insets.md,
              horizontal: Insets.xs,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: Insets.sm,
              children: [
                Icon(action.icon, color: theme.colorScheme.primary),
                Text(
                  action.label,
                  style: theme.textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
