enum OpportunityCategory {
  hackathon('Hackathon'),
  internship('Internship'),
  competition('Competition'),
  scholarship('Scholarship'),
  workshop('Workshop'),
  certification('Certification'),
  conference('Conference'),
  fellowship('Fellowship'),
  paper('Paper submission'),
  webinar('Webinar'),
  placement('Placement'),
  other('Other');

  const OpportunityCategory(this.label);
  final String label;
}

enum ParticipationType {
  individual('Individual'),
  team('Team');

  const ParticipationType(this.label);
  final String label;
}

enum OpportunityStatus {
  interested('Interested'),
  registered('Registered'),
  inProgress('In progress'),
  submitted('Submitted'),
  shortlisted('Shortlisted'),
  selected('Selected'),
  rejected('Rejected'),
  winner('Winner'),
  completed('Completed'),
  withdrawn('Withdrawn');

  const OpportunityStatus(this.label);
  final String label;

  /// Still needs the user's attention.
  bool get isActive =>
      !const {rejected, winner, completed, withdrawn}.contains(this);

  /// Remaining milestones no longer matter, so their reminders are silenced.
  bool get isAbandoned => this == rejected || this == withdrawn;
}
