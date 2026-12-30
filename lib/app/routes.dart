import '../core/domain/record_ref.dart';

abstract final class Routes {
  static const home = '/';
  static const opportunities = '/opportunities';
  static const calendar = '/calendar';
  static const events = '/events';
  static const analytics = '/analytics';

  // Full-screen routes, pushed above the bottom navigation.
  static const interviews = '/interviews';
  static const deadlines = '/deadlines';
  static const search = '/search';
  static const smartImport = '/import';
  static const alerts = '/alerts';
  static const newAlert = '/alerts/new';
  static const money = '/money';
  static const moneyReport = '/money/report';
  static const moneySettings = '/money/settings';
  static const settings = '/settings';
  static const upcomingReminders = '/reminders';
  static const reminderSettings = '/settings/reminders';
  static const backup = '/settings/backup';
  static const privacy = '/settings/privacy';

  static String _new(String path, String? category) =>
      category == null ? '$path/new' : '$path/new?category=$category';

  static String newOpportunity([String? category]) =>
      _new('/opportunity', category);
  static String newEvent([String? category]) => _new('/event', category);
  static const newInterview = '/interview/new';
  static const newDeadline = '/deadline/new';
  static String newMilestone(String opportunityId) =>
      '/opportunity/$opportunityId/milestone';
  static String newRound(String interviewId) => '/interview/$interviewId/round';

  static String newMoneyEntry({required bool income}) =>
      income ? '/money/new?income=true' : '/money/new';
  static String moneyEntry(String id) => '/money/entry/$id';

  /// Where a tapped notification leads, or null if [payload] is unknown.
  static String? forPayload(String? payload) {
    if (payload == money) return money;
    final ref = RecordRef.tryParse(payload);
    return ref == null ? null : record(ref);
  }

  /// The screen that shows a record. Milestones and rounds open their editor.
  static String record(RecordRef ref) => switch (ref.type) {
    RecordType.milestone || RecordType.round => edit(ref),
    _ => '/${ref.type.name}/${ref.id}',
  };

  /// The info card with its QR code.
  static String card(RecordRef ref) => '/${ref.type.name}/${ref.id}/card';

  static String edit(RecordRef ref) => '/${ref.type.name}/${ref.id}/edit';
}
