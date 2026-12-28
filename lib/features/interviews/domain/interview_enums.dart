enum JobType {
  fullTime('Full-time'),
  internship('Internship'),
  partTime('Part-time'),
  contract('Contract'),
  other('Other');

  const JobType(this.label);
  final String label;
}

enum InterviewStatus {
  applied('Applied'),
  assessment('Assessment'),
  shortlisted('Shortlisted'),
  interviewScheduled('Interview scheduled'),
  interviewCompleted('Interview completed'),
  selected('Selected'),
  rejected('Rejected'),
  onHold('On hold');

  const InterviewStatus(this.label);
  final String label;

  bool get isActive => this != selected && this != rejected;
}

enum RoundKind {
  assessment('Assessment'),
  interview('Interview');

  const RoundKind(this.label);
  final String label;
}

enum InterviewMode {
  online('Online'),
  inPerson('In person'),
  phone('Phone');

  const InterviewMode(this.label);
  final String label;
}

enum RoundState {
  scheduled('Scheduled'),
  completed('Completed'),
  cancelled('Cancelled');

  const RoundState(this.label);
  final String label;
}

enum RoundOutcome {
  pending('Awaiting result'),
  passed('Passed'),
  failed('Not passed');

  const RoundOutcome(this.label);
  final String label;
}

enum ChecklistKind {
  question('Questions to prepare'),
  document('Documents required');

  const ChecklistKind(this.label);
  final String label;
}
