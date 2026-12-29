import '../../../core/domain/local_date.dart';
import '../../events/domain/event_enums.dart';
import '../../milestones/domain/milestone_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';

/// A value read from the text. [doubt] says why the user should check it.
class Found<T> {
  const Found(this.value, {this.doubt});

  final T value;
  final String? doubt;
}

/// What a date in the text is for.
enum DateKind {
  registration('Registration deadline', MilestoneCategory.registrationDeadline),
  submission('Submission deadline', MilestoneCategory.submissionDeadline),
  // Saved as a deadline, so that it gets a deadline's reminders.
  fellowship(
    'Fellowship application deadline',
    MilestoneCategory.submissionDeadline,
  ),
  shortlisting('Shortlisting', MilestoneCategory.shortlisting),
  interview('Interview', MilestoneCategory.interview),
  round('Round', MilestoneCategory.round),
  result('Results', MilestoneCategory.resultAnnouncement),
  event('Event', MilestoneCategory.finalEvent),
  other('Other date', MilestoneCategory.custom);

  const DateKind(this.label, this.category);
  final String label;
  final MilestoneCategory category;

  /// Happens before the event.
  bool get isDeadline =>
      this == registration || this == submission || this == fellowship;
}

class FoundDate {
  const FoundDate({
    required this.kind,
    required this.title,
    required this.date,
    required this.source,
    this.endDate,
    this.time,
    this.endTime,
    this.doubt,
  });

  final DateKind kind;

  /// More exact than the kind's label, for example "Abstract submission".
  final String title;
  final LocalDate date;

  /// The last day, if the text gives a range.
  final LocalDate? endDate;
  final LocalTime? time;
  final LocalTime? endTime;

  /// The words around the date, so the user can compare.
  final String source;
  final String? doubt;

  FoundDate copyWith({
    DateKind? kind,
    String? title,
    LocalTime? time,
    LocalTime? endTime,
    String? doubt,
  }) => FoundDate(
    kind: kind ?? this.kind,
    title: title ?? this.title,
    date: date,
    endDate: endDate,
    time: time ?? this.time,
    endTime: endTime ?? this.endTime,
    source: source,
    doubt: doubt ?? this.doubt,
  );
}

/// Everything read from a pasted text. Null means that the text does not say.
class ExtractedDetails {
  const ExtractedDetails({
    required this.originalText,
    required this.dates,
    required this.support,
    required this.topics,
    required this.contacts,
    required this.isTeam,
    this.name,
    this.organizer,
    this.category,
    this.eventCategory = EventCategory.custom,
    this.location,
    this.registrationUrl,
    this.websiteUrl,
    this.eligibility,
    this.teamSize,
  });

  final String originalText;
  final Found<String>? name;
  final Found<String>? organizer;
  final Found<OpportunityCategory>? category;

  /// Used if the user saves it as an event.
  final EventCategory eventCategory;
  final Found<String>? location;
  final String? registrationUrl;
  final String? websiteUrl;
  final List<FoundDate> dates;

  /// Fees, prizes and benefits, one per line. What the text does not mention
  /// is not listed.
  final List<String> support;
  final String? eligibility;
  final String? teamSize;
  final List<String> topics;
  final List<String> contacts;
  final bool isTeam;

  /// Something to apply or register for, rather than just a date to remember.
  bool get looksLikeOpportunity =>
      category != null || dates.any((d) => d.kind.isDeadline);

  bool get isEmpty =>
      dates.isEmpty &&
      category == null &&
      organizer == null &&
      location == null &&
      registrationUrl == null &&
      websiteUrl == null;
}
