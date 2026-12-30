import '../../../core/domain/local_date.dart';
import '../../events/domain/event_enums.dart';
import '../../milestones/domain/milestone_enums.dart';
import 'reminder_spec.dart';

const _morning = LocalTime(9, 0);

/// Record groups whose new entries start with the same reminders. The user can
/// change each list in Settings.
enum ReminderGroup {
  opportunityDeadline('Opportunity deadlines', [
    ReminderSpec.daysBefore(4, _morning),
    ReminderSpec.daysBefore(0, _morning),
  ]),
  announcement('Shortlisting and results', [
    ReminderSpec.daysBefore(0, _morning),
  ]),
  otherMilestone('Other milestones', [ReminderSpec.daysBefore(1, _morning)]),
  interview('Interviews', [
    ReminderSpec.daysBefore(1, _morning),
    ReminderSpec.minutesBefore(60),
  ]),
  birthday('Birthdays and anniversaries', [
    ReminderSpec.daysBefore(1, _morning),
    ReminderSpec.daysBefore(0, _morning),
  ]),
  contest('Contests, daily and weekly alerts', [
    ReminderSpec.minutesBefore(15),
    ReminderSpec.minutesBefore(0),
  ]),
  event('Other events', [ReminderSpec.daysBefore(1, _morning)]),
  deadline('General deadlines', [
    ReminderSpec.daysBefore(4, _morning),
    ReminderSpec.daysBefore(1, _morning),
    ReminderSpec.daysBefore(0, _morning),
  ]);

  const ReminderGroup(this.label, this.initial);

  factory ReminderGroup.forMilestone(MilestoneCategory category) {
    if (category.isDeadline) return opportunityDeadline;
    if (category.isAnnouncement) return announcement;
    return otherMilestone;
  }

  factory ReminderGroup.forEvent(EventCategory category) {
    if (category == EventCategory.contest) return contest;
    return category.repeatsYearly ? birthday : event;
  }

  final String label;
  final List<ReminderSpec> initial;
}
