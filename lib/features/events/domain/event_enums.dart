enum EventCategory {
  birthday('Birthday'),
  anniversary('Anniversary'),
  festival('Festival'),
  college('College event'),
  personal('Personal'),
  meeting('Meeting'),
  celebration('Celebration'),
  contest('Contest'),
  custom('Custom');

  const EventCategory(this.label);
  final String label;

  bool get repeatsYearly => this == birthday || this == anniversary;
}

enum Recurrence {
  none('Does not repeat', ''),
  daily('Daily', 'day'),
  weekly('Weekly', 'week'),
  monthly('Monthly', 'month'),
  yearly('Yearly', 'year');

  const Recurrence(this.label, this.unit);
  final String label;
  final String unit;
}

/// When a 29 February event is celebrated in other years.
enum LeapDayRule {
  feb28('28 February'),
  mar1('1 March');

  const LeapDayRule(this.label);
  final String label;
}
