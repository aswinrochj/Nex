import '../../../core/domain/local_date.dart';
import '../../../core/domain/record_ref.dart';
import '../../events/domain/event_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';
import 'extracted_details.dart';

/// What the user has checked and wants to save.
class ImportDraft {
  const ImportDraft({
    required this.type,
    required this.name,
    required this.category,
    required this.eventCategory,
    required this.dates,
    this.organizer,
    this.location,
    this.registrationUrl,
    this.websiteUrl,
    this.details,
    this.isTeam = false,
    this.originalText,
  });

  /// An opportunity or an event.
  final RecordType type;
  final String name;
  final String? organizer;
  final OpportunityCategory category;
  final EventCategory eventCategory;
  final String? location;
  final String? registrationUrl;
  final String? websiteUrl;
  final String? details;
  final bool isTeam;
  final List<DraftDate> dates;

  /// Kept as a note. Null if the user does not want that.
  final String? originalText;

  DraftDate? get event =>
      dates.where((d) => d.kind == DateKind.event).firstOrNull;
}

class DraftDate {
  const DraftDate({
    required this.kind,
    required this.title,
    required this.date,
    this.endDate,
    this.time,
    this.endTime,
  });

  final DateKind kind;
  final String title;
  final LocalDate date;
  final LocalDate? endDate;
  final LocalTime? time;
  final LocalTime? endTime;
}

/// A saved record that may be the same thing.
class PossibleDuplicate {
  const PossibleDuplicate(this.ref, this.name, this.reasons);

  final RecordRef ref;
  final String name;
  final List<String> reasons;
}

/// The facts that are compared to find duplicates.
class Fingerprint {
  const Fingerprint({
    required this.name,
    this.organizer,
    this.date,
    this.links = const [],
  });

  final String name;
  final String? organizer;
  final LocalDate? date;
  final Iterable<String?> links;

  static final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  static const _fillers = {'the', 'a', 'an', 'of', 'on', 'in', 'for', 'and'};

  static Set<String> _words(String text) => {
    for (final word in text.toLowerCase().split(_separators))
      if (word.isNotEmpty && !_fillers.contains(word)) word,
  };

  static String? _link(String? url) {
    final uri = url == null ? null : Uri.tryParse(url.toLowerCase());
    if (uri == null) return null;
    final path = uri.path.replaceFirst(RegExp(r'/+$'), '');
    return '${uri.host.replaceFirst(RegExp(r'^www\.'), '')}$path?${uri.query}';
  }

  /// Why this and [other] may be the same. Empty if they are probably not.
  List<String> compare(Fingerprint other) {
    final (mine, theirs) = (_words(name), _words(other.name));
    final all = mine.union(theirs).length;
    final overlap = all == 0 ? 0 : mine.intersection(theirs).length / all;
    final sameLink = links
        .map(_link)
        .nonNulls
        .toSet()
        .intersection(other.links.map(_link).nonNulls.toSet())
        .isNotEmpty;
    final sameDate = date != null && date == other.date;
    final sameOrganizer =
        organizer != null &&
        organizer!.toLowerCase() == other.organizer?.toLowerCase();

    final isLikely =
        sameLink ||
        overlap >= 0.75 ||
        (overlap >= 0.5 && (sameDate || sameOrganizer));
    return [
      if (isLikely) ...[
        if (overlap == 1) 'Same name' else if (overlap >= 0.5) 'Similar name',
        if (sameLink) 'Same link',
        if (sameDate) 'Same date',
        if (sameOrganizer) 'Same organizer',
      ],
    ];
  }
}
