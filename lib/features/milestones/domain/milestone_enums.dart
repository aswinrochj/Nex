enum MilestoneCategory {
  registrationDeadline('Registration deadline'),
  submissionDeadline('Submission deadline'),
  shortlisting('Shortlisting'),
  interview('Interview'),
  round('Round'),
  resultAnnouncement('Result announcement'),
  finalEvent('Final event'),
  custom('Custom');

  const MilestoneCategory(this.label);
  final String label;

  bool get isDeadline =>
      this == registrationDeadline || this == submissionDeadline;
  bool get isAnnouncement => this == shortlisting || this == resultAnnouncement;
}

/// What the user has recorded. See `MilestoneStatus` for what is displayed.
enum MilestoneState { pending, completed, cancelled }
