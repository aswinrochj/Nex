enum DeadlineCategory {
  assignment('Assignment'),
  project('Project submission'),
  exam('Examination'),
  certification('Certification exam'),
  personal('Personal task'),
  renewal('Document renewal'),
  other('Other');

  const DeadlineCategory(this.label);
  final String label;
}

enum Priority {
  low('Low'),
  medium('Medium'),
  high('High'),
  critical('Critical');

  const Priority(this.label);
  final String label;
}

enum DeadlineStatus {
  pending('Pending'),
  inProgress('In progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const DeadlineStatus(this.label);
  final String label;

  bool get isOpen => this == pending || this == inProgress;
}
