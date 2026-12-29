import '../../../core/domain/local_date.dart';
import '../../../core/utilities/validators.dart';
import '../../events/domain/event_enums.dart';
import '../../opportunities/domain/opportunity_enums.dart';
import 'date_finder.dart';
import 'extracted_details.dart';

/// More than any announcement needs, and still read in an instant.
const maxImportLength = 20000;

RegExp _re(String source) => RegExp(source, caseSensitive: false);

/// Reads the details of one event or opportunity from plain text.
///
/// Only fixed rules are used: the same text always gives the same result, and
/// nothing leaves the phone. What the text does not say stays empty, and what
/// the rules had to assume carries a doubt for the user to check.
ExtractedDetails extractDetails(String input, {required LocalDate today}) {
  final text = _normalise(input);
  final reader = _Reader(text);
  final category = reader.category();
  final dates = _DateReader(text, reader, today, category?.value).read();
  final (name, presenter) = reader.nameAndPresenter;
  final organizer = reader.organizer() ?? presenter;
  final links = reader.links();
  final teamSize = reader.teamSize();
  return ExtractedDetails(
    originalText: input.trim(),
    name: name,
    organizer: organizer?.value == name?.value ? null : organizer,
    category: category,
    eventCategory: reader.eventCategory(),
    location: reader.location(),
    registrationUrl: links.registration,
    websiteUrl: links.website,
    dates: dates,
    support: reader.support(),
    eligibility: reader.eligibility(),
    teamSize: teamSize,
    topics: reader.topics(),
    contacts: reader.contacts(),
    isTeam: teamSize != null,
  );
}

/// Evens out spaces, quotes, chat formatting and abbreviations, so that the
/// rules see one way of writing things.
String _normalise(String input) {
  var text = input
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .replaceAll(RegExp('[\u200B-\u200F\u2060\uFEFF\uFE0F]'), '')
      .replaceAll(RegExp('[\u2018\u2019]'), "'")
      .replaceAll(RegExp('[\u201C\u201D]'), '"')
      // Bold, italic and strikethrough in chat messages.
      .replaceAll('*', '')
      .replaceAll(RegExp(r'(?<!\S)[_~]+|[_~]+(?!\S)'), '')
      .replaceAll(RegExp(r'[^\S\n]+'), ' ');
  text = text
      .replaceAllMapped(_re(r'\b([ap])\.\s?m\b\.?'), (m) => '${m[1]}m')
      .replaceAllMapped(
        _re(
          r'\b(rs|dr|prof|mr|mrs|ms|st|no|approx|jan|feb|mar|apr|jun|jul|aug|'
          r'sept?|oct|nov|dec)\.(?=\s?\S)',
        ),
        (m) => m[1]!,
      );
  return text.split('\n').map((line) => line.trim()).join('\n').trim();
}

final _breaks = RegExp(r'\n|[.!?;|•](?=\s|$)');

const _eventNoun =
    r'(?:hackathon|hackfest|ideathon|conference|symposium|summit|congress|'
    r'colloquium|workshop|bootcamp|boot camp|webinar|seminar|fellowship|'
    r'scholarship|internship|interns?|challenge|competition|contest|olympiad|'
    r'quiz|programme|program|festival|fest|expo|meetup|meet|drive|course|'
    r'certification|training|school|conclave|marathon|jam|awards?|party|'
    r'birthday|wedding|celebration|ceremony|orientation|talk|lecture)';

/// Words in an order of precision: the first match wins.
final _categories = <(RegExp, OpportunityCategory)>[
  (
    _re(r'\b(?:hackathon|hackfest|ideathon|game jam)s?\b'),
    OpportunityCategory.hackathon,
  ),
  (_re(r'\b(?:call for papers|cfp)\b'), OpportunityCategory.paper),
  (_re(r'\bwebinars?\b'), OpportunityCategory.webinar),
  (
    _re(
      r'\b(?:workshop|boot ?camp|hands-on training|faculty development|fdp|training program(?:me)?)s?\b',
    ),
    OpportunityCategory.workshop,
  ),
  (
    _re(r'\b(?:conference|symposium|summit|congress|colloquium|conclave)s?\b'),
    OpportunityCategory.conference,
  ),
  (_re(r'\bfellowships?\b'), OpportunityCategory.fellowship),
  (_re(r'\bscholarships?\b'), OpportunityCategory.scholarship),
  (
    _re(
      r'\b(?:campus (?:placement|drive|recruitment)|placement drive|recruitment drive|off-?campus|walk-?in|hiring|job opening|full-?time role)s?\b',
    ),
    OpportunityCategory.placement,
  ),
  (_re(r'\b(?:internship|intern)s?\b'), OpportunityCategory.internship),
  (
    _re(r'\b(?:competition|contest|challenge|olympiad|quiz|ctf|ideation)s?\b'),
    OpportunityCategory.competition,
  ),
  (
    _re(r'\b(?:certification|certificate course)s?\b'),
    OpportunityCategory.certification,
  ),
];

final _topics = <(RegExp, String)>[
  (_re(r'\b(?:vlsi|semiconductors?|chip design)\b'), 'VLSI and semiconductor'),
  (_re(r'\bfpgas?\b'), 'FPGA'),
  (_re(r'\b(?:rtl|verilog|vhdl)\b'), 'RTL design'),
  (_re(r'\bphysical design\b'), 'Physical design'),
  (_re(r'\banalog(?:ue)?(?: ic| circuit| design)'), 'Analog IC design'),
  (
    _re(r'\b(?:uvm|(?:design|functional|formal|soc|asic) verification)\b'),
    'Verification',
  ),
  (_re(r'\bembedded\b'), 'Embedded systems'),
  (_re(r'\b(?:iot|internet of things)\b'), 'IoT'),
  (
    _re(
      r'\b(?:ai|ml|artificial intelligence|machine learning|deep learning|gen ?ai|llms?)\b',
    ),
    'AI and ML',
  ),
  (_re(r'\brobot(?:s|ics)?\b'), 'Robotics'),
  (_re(r'\b(?:cyber ?security|ctf)\b'), 'Cybersecurity'),
  (
    _re(
      r'\b(?:software|web|app|full-?stack|flutter|android) (?:development|engineering|developer)',
    ),
    'Software development',
  ),
  (_re(r'\belectronics?\b'), 'Electronics'),
];

const _cities = [
  'Ahmedabad', 'Bangalore', 'Bengaluru', 'Bhopal', 'Bhubaneswar', //
  'Chandigarh', 'Chennai', 'Coimbatore', 'New Delhi', 'Delhi', 'Goa',
  'Gurgaon', 'Gurugram', 'Guwahati', 'Hyderabad', 'Indore', 'Jaipur',
  'Kanpur', 'Kharagpur', 'Kochi', 'Kolkata', 'Kozhikode', 'Lucknow',
  'Madurai', 'Mangaluru', 'Manipal', 'Mumbai', 'Mysore', 'Mysuru', 'Nagpur',
  'Noida', 'Patna', 'Pune', 'Roorkee', 'Salem', 'Surat',
  'Thiruvananthapuram', 'Tiruchirappalli', 'Trichy', 'Trivandrum', 'Vellore',
  'Vijayawada', 'Visakhapatnam', 'Warangal', //
];
final _city = RegExp('\\b(?:${_cities.join('|')})\\b');

final _url = _re(
  r'(?<![@\w])(?:https?://|www\.)[^\s<>"]+|'
  r'(?<![@\w./])(?:[a-z0-9-]{2,63}\.){1,5}(?:com|org|in|io|net|edu|co|dev|ai|app|me|'
  r'ly|gle|tech|events?)\b(?:/[^\s<>"]*)?(?!@)',
);
final _email = _re(
  r'(?<![\w.+-])[\w.+-]{1,64}@[\w-]{1,63}(?:\.[\w-]{1,63}){1,5}\b',
);
final _phone = RegExp(
  r'(?<![\d/])(?:\+\d{1,3}[ -]?)?(?:[6-9]\d{4}[ -]?\d{5}|\d{3}[ -]\d{3}[ -]\d{4})(?!\d)',
);
final _amount = _re(
  r'(?:up ?to |worth )?'
  r'(?:(?:₹|\$|€|£|\b(?:rs|inr|usd|eur)\b)\s?\d[\d,]*(?:\.\d+)?'
  r'(?:\s?(?:k|lakhs?|lacs?|crores?|million)\b)?|'
  r'\b\d[\d,]*(?:\.\d+)?\s?(?:k|lakhs?|lacs?|crores?)?\s?'
  r'(?:rupees|inr|usd|dollars|euros)\b|'
  r'\b\d[\d,.]*\s?(?:lakhs?|crores?)\b)'
  r'(?:\s?(?:per|/|a)\s?(?:month|team|person|head|participant|year)\b)?',
);

class _Reader {
  _Reader(this.text)
    : clauses = [
        for (final clause in text.split(_breaks))
          if (clause.trim().isNotEmpty) clause.trim(),
      ],
      lines = [
        for (final line in _mask(text).split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ];

  final String text;
  final List<String> clauses;

  /// Without dates and links, which would otherwise end up in names.
  final List<String> lines;

  static String _mask(String text) {
    final masked = StringBuffer();
    var at = 0;
    for (final date in findDates(text)) {
      masked
        ..write(text.substring(at, date.from))
        ..write('|');
      at = date.to;
    }
    masked.write(text.substring(at));
    return '$masked'.replaceAll(_email, '|').replaceAll(_url, '|');
  }

  /// The value after a label at the start of a line, as in "Venue: Main hall".
  String? _labelled(String labels) {
    RegExp pattern(String end) => RegExp(
      '^[^\\p{L}\\p{N}]*(?:$labels)\\s*$end',
      caseSensitive: false,
      unicode: true,
    );
    final withValue = pattern(r'(?::|-|–|—)+\s*(.+)');
    final alone = pattern(r':?$');
    final parts = [
      for (final line in lines)
        for (final part in line.split(_breaks))
          if (part.trim().isNotEmpty) part.trim(),
    ];
    for (final (index, line) in parts.indexed) {
      final value = _tidy(withValue.firstMatch(line)?[1]);
      if (value != null) return value;
      // The value can be on the next line.
      if (alone.hasMatch(line) && index + 1 < parts.length) {
        return _tidy(parts[index + 1]);
      }
    }
    return null;
  }

  /// Cuts [value] at the first gap and removes emoji and loose punctuation.
  static String? _tidy(String? value) {
    if (value == null) return null;
    var tidy = value
        .split('|')
        .first
        .replaceFirst(RegExp(r'^[^\p{L}\p{N}₹$]+', unicode: true), '')
        .replaceFirst(RegExp(r'[^\p{L}\p{N})"+!%]+$', unicode: true), '');
    tidy = tidy.replaceFirst(
      _re(r'\s+(?:on|in|at|from|for|of|and|the|by|to|with|is|will)$'),
      '',
    );
    tidy = tidy.replaceFirst(
      _re(r'[ ,]+(?:on )?(?:mon|tues|wednes|thurs|fri|satur|sun)day$'),
      '',
    );
    if (tidy.length > 120) tidy = tidy.substring(0, 120).trimRight();
    return RegExp(r'\p{L}', unicode: true).hasMatch(tidy) ? tidy : null;
  }

  // ---- Name and organizer

  static const _titleWord = r"[A-Z0-9][\w'+/&-]*(?:\.[\w'+/&-]+)*";
  static final _title = RegExp(
    '(?:$_eventNoun (?:on|about|for) )?$_titleWord(?:(?: (?:of|on|in|for|and|the|to|with|&|-|–|:))* $_titleWord|: ?$_titleWord)*',
  );
  static final _held = _re(
    r'^(?:the )?(.{4,120}?),? (?:(?:will|shall|is to|is going to) (?:be |take )|'
    r'is (?:being )?(?:held|scheduled|conducted|organi[sz]ed|back)|'
    r'takes place|starts|begins|is happening)\b',
  );
  static final _presents = _re(
    r'\b(?:presents?|is organi[sz]ing|organi[sz]es|is conducting|conducts|'
    r'is hosting|hosts|announces|is announcing|introduces|introducing|'
    r'invites? .{0,40}?(?:to|for)|join us (?:for|at)|'
    r'register (?:now )?for|participate in|welcome to|'
    r'(?:applications?|registrations?) (?:(?:are|is) )?(?:now )?open for|'
    r'is (?:now )?(?:hiring|offering|looking for))\b:?\s*'
    r'(?:(?:a|an|the|our|its|their) )?',
  );
  static final _noun = _re('\\b$_eventNoun\\b');
  static final _greeting = _re(
    r'^(?:hi|hello|hey|dear|greetings|good (?:morning|afternoon|evening)|'
    r'attention|note|important|register|registration|apply|link|date|venue|'
    r'last date|deadline|time|join|come|teams?|final submission|results?|'
    r'submission|open to|free|contact|prizes?)\b',
  );
  static final _sentence = _re(
    r'\b(?:will|is|are|has|have|was|may|must|you|your|we|our|please|can)\b',
  );

  /// The name without its introduction and its organizer.
  late final (Found<String>?, Found<String>?) nameAndPresenter = () {
    final (name, presenter) = _nameAndPresenter();
    if (name == null) return (name, presenter);
    var value = name.value
        .replaceFirst(
          _re(
            r'^(?:call for papers|announcing|introducing|join us (?:for|at))\W+',
          ),
          '',
        )
        .replaceFirst(_re('(?<=\\b$_eventNoun) by .*\$'), '');
    if (value.isEmpty) value = name.value;
    value = value[0].toUpperCase() + value.substring(1);
    return (Found(value, doubt: name.doubt), presenter);
  }();

  (Found<String>?, Found<String>?) _nameAndPresenter() {
    final label = _labelled(
      r'(?:event|program(?:me)?|hackathon|conference|workshop|course)?\s*'
      r'(?:name|title)|event|topic|position|role',
    );
    Found<String>? presenter;
    Found<String>? presented;
    for (final line in lines) {
      final match = _presents.firstMatch(line);
      if (match == null) continue;
      final rest = _title.matchAsPrefix(line, match.end)?[0];
      final name = _withoutPlace(_tidy(rest));
      if (name == null || (!_noun.hasMatch(name) && name.length < 4)) continue;
      if (_greeting.hasMatch(name)) continue;
      presented = Found(name);
      final before = _tidy(line.substring(0, match.start).split(_breaks).last);
      if (before != null &&
          RegExp('^(?:The )?[A-Z]').hasMatch(before) &&
          !_greeting.hasMatch(before) &&
          before.length <= 80) {
        presenter = Found(before.replaceFirst(RegExp('^The '), ''));
      }
      break;
    }
    if (label != null) return (Found(label), presenter);

    for (final clause in clauses) {
      final subject = _tidy(_held.firstMatch(_mask(clause))?[1]);
      if (subject != null &&
          _noun.hasMatch(subject) &&
          RegExp('[A-Z]').hasMatch(subject) &&
          !_greeting.hasMatch(subject) &&
          !_sentence.hasMatch(subject)) {
        return (Found(subject), presenter);
      }
    }
    if (presented != null) return (presented, presenter);

    bool isTitle(String line) =>
        line.length >= 4 &&
        line.split(' ').length <= 14 &&
        !_greeting.hasMatch(line) &&
        !_sentence.hasMatch(line);
    final titles = [
      for (final line in lines.take(8))
        for (final part in line.split(_breaks))
          if (_tidy(part) case final tidy? when isTitle(tidy)) tidy,
    ];
    final withNoun = titles.where(_noun.hasMatch).firstOrNull;
    if (withNoun != null) return (Found(_withoutPlace(withNoun)!), presenter);
    final first = titles.firstOrNull;
    if (first != null && lines.first.contains(first)) {
      const doubt = 'Taken from the first line. Check the name.';
      return (Found(first, doubt: doubt), presenter);
    }

    const unsure = 'This is a guess. Check the name.';
    for (final line in lines) {
      for (final match in _title.allMatches(line)) {
        final name = _withoutPlace(_tidy(match[0]));
        if (name != null && name.contains(' ') && _noun.hasMatch(name)) {
          return (Found(name, doubt: unsure), presenter);
        }
      }
    }
    return (first == null ? null : Found(first, doubt: unsure), presenter);
  }

  /// "Design Summit in Pune" is the Design Summit.
  static String? _withoutPlace(String? name) {
    final place = name == null
        ? null
        : RegExp(' (?:in|at) (?:${_cities.join('|')})\$').firstMatch(name);
    return place == null ? name : name!.substring(0, place.start);
  }

  Found<String>? organizer() {
    final label = _labelled(
      r'organi[sz](?:ed by|ers?|ing (?:body|committee|institute))|'
      r'(?:hosted|conducted|presented) by|hosts?|company|institut(?:e|ion)|'
      r'organi[sz]ation',
    );
    if (label != null) return Found(label);
    final by = _re(
      r'\b(?:organi[sz]ed|hosted|conducted|presented|offered|sponsored) '
      r'(?:jointly )?by (?:the )?',
    );
    for (final line in lines) {
      final match = by.firstMatch(line);
      if (match == null) continue;
      final value = _tidy(
        line
            .substring(match.end)
            .split(_breaks)
            .first
            .split(
              _re(
                r'\(| (?:on|from|in (?:collaboration|association)|will|at|is|for)\b',
              ),
            )
            .first,
      );
      if (value != null) return Found(value);
    }
    // "Placement drive by Zoho"
    final after = RegExp(
      '\\b([A-Za-z]+) by (?:the )?'
      '($_titleWord(?: (?:of |and |for )?$_titleWord)*)',
    );
    for (final line in lines) {
      final match = after.firstMatch(line);
      if (match == null || !_noun.hasMatch(match[1]!)) continue;
      if (_tidy(match[2]) case final value?) return Found(value);
    }
    return null;
  }

  // ---- Kind

  Found<OpportunityCategory>? category() {
    final name = nameAndPresenter.$1?.value;
    for (final part in [?name, text]) {
      final matches = [
        for (final (pattern, category) in _categories)
          if (pattern.hasMatch(part)) category,
      ];
      if (matches.isEmpty) continue;
      return Found(
        matches.first,
        doubt: part == name || matches.length == 1
            ? null
            : 'The text mentions several kinds. Check this one.',
      );
    }
    return null;
  }

  EventCategory eventCategory() {
    const rules = {
      r'\bbirthday\b': EventCategory.birthday,
      r'\banniversary\b': EventCategory.anniversary,
      r'\b(?:college|campus|department|orientation|freshers|farewell|convocation)\b':
          EventCategory.college,
      r'\b(?:festival|diwali|christmas|eid|holi|onam|pongal)\b':
          EventCategory.festival,
      r'\b(?:meeting|meetup|meet|call|sync)\b': EventCategory.meeting,
      r'\b(?:party|wedding|celebration|reception|dinner)\b':
          EventCategory.celebration,
    };
    for (final MapEntry(key: words, value: category) in rules.entries) {
      if (_re(words).hasMatch(text)) return category;
    }
    return EventCategory.custom;
  }

  List<String> topics() => [
    for (final (pattern, topic) in _topics)
      if (pattern.hasMatch(text)) topic,
  ];

  // ---- Place, links and people

  static final _online = _re(
    r'\b(?:online|virtual(?:ly)?|google meet|zoom|ms teams|microsoft teams)\b',
  );

  Found<String>? location() {
    final label = _labelled('venue|location|place|where|mode|city');
    if (label != null) return Found(label);
    final isHeld = _re(
      r'\b(?:held|conducted|hosted|organi[sz]ed|takes? place|happening|'
      r'join us|scheduled|venue|starts|begins)\b',
    );
    final place = RegExp(
      r"\b(?:in|at) (?:the )?([A-Z][\w'.&-]*(?:,? (?:of |and |the )?[A-Z][\w'.&-]*)*)",
    );
    for (final clause in clauses.where(isHeld.hasMatch)) {
      final match = place.allMatches(_mask(clause)).lastOrNull;
      final value = _tidy(match?[1]);
      if (value != null && !_topics.any((t) => t.$1.hasMatch(value))) {
        return Found(value);
      }
    }
    // "16 January, 10 am, Marina Cafe" or "... at Seminar Hall"
    final afterTime = RegExp(
      r'(?:\b[aApP][mM],?|\||\bat) (?:at |in )?(?:the )?'
      r"([A-Z][\w'&-]+(?:,? [A-Z][\w'&-]*)+)",
    );
    for (final clause in clauses.where((c) => findDates(c).isNotEmpty)) {
      final value = _tidy(afterTime.firstMatch(_mask(clause))?[1]);
      if (value != null) {
        return Found(value, doubt: 'Check that this is the place.');
      }
    }
    final city = _city.firstMatch(text)?[0];
    if (city != null) {
      return Found(city, doubt: 'Check that the event takes place here.');
    }
    return _online.hasMatch(text) ? const Found('Online') : null;
  }

  ({String? registration, String? website}) links() {
    String? registration;
    String? website;
    var above = '';
    final isForm = _re(
      r'forms?\.|/forms?|unstop|devfolio|devpost|register|apply|registration',
    );
    final isAsked = _re(
      r'regist|apply|application|sign ?up|enrol|\brsvp|form\b',
    );
    final isSite = _re(r'\b(?:web)?site\b|details|visit|more info|know more');
    for (final line in text.split('\n')) {
      var from = 0;
      for (final match in _url.allMatches(line)) {
        final link = match[0]!.replaceFirst(RegExp(r"[.,;:!?)\]'}]+$"), '');
        final uri = parseWebUrl(link);
        if (uri == null) continue;
        final before = line.substring(from, match.start);
        from = match.end;
        final context = before.trim().length < 3 ? '$above $before' : before;
        final isRegistration =
            isForm.hasMatch(link) ||
            (isAsked.hasMatch(context) && !isSite.hasMatch(context));
        if (isRegistration) {
          registration ??= '$uri';
        } else {
          website ??= '$uri';
        }
      }
      if (line.isNotEmpty) above = line;
    }
    return (registration: registration, website: website);
  }

  List<String> contacts() => {
    for (final match in _email.allMatches(text)) match[0]!,
    for (final match in _phone.allMatches(text.replaceAll(_url, ' ')))
      match[0]!.trim(),
  }.take(6).toList();

  String? eligibility() {
    final label = _labelled(
      r'eligibility(?: criteria)?|who can (?:apply|participate|join|attend)|'
      r'eligible|open to',
    );
    if (label != null) return label;
    final rule = _re(
      r'\b(?:open (?:only )?(?:to|for) (?:all )?(?!the\b)[a-z]|eligible|'
      r'only (?:for )?(?:students|undergraduates))',
    );
    return _short(clauses.where(rule.hasMatch).firstOrNull)
        ?.replaceFirst(_re(r'^(?:eligible|eligibility|open to)\s*:\s*'), '');
  }

  String? teamSize() {
    final match = _re(
      r'\bteams? (?:size|of)\s*:?\s*(?:up ?to |max(?:imum)? )?(\d{1,2})'
      r'(?:\s*(?:-|–|to)\s*(\d{1,2}))?|\b(\d{1,2})\s*(?:-|–|to)\s*(\d{1,2}) '
      r'members\b',
    ).firstMatch(text);
    if (match == null) return null;
    final (from, to) = (match[1] ?? match[3], match[2] ?? match[4]);
    if (to != null) return '$from to $to';
    return match[0]!.contains(_re('up ?to|max')) ? 'up to $from' : from;
  }

  // ---- Money and support

  static final _tentative = _re(
    r'\b(?:may|might|subject to|possible|to be (?:confirmed|announced)|tba)\b',
  );
  static final _limited = _re(
    r'\b(?:selected|shortlisted|eligible|limited|top \d+)\b',
  );

  static final _benefits = <(RegExp, String)>[
    (
      _re(
        r'\bcover(?:s|ed|ing)?\b.{0,20}\btravel\b|\btravel (?:reimbursement|support|grant|allowance|expenses?|assistance)|\btravel\b(?=.*\b(?:reimburs|covered|provided|support))|\breimburse.*\btravel',
      ),
      'Travel',
    ),
    (_re(r'\b(?:accommodation|lodging|hostel|free stay)\b'), 'Accommodation'),
    (_re(r'\b(?:food|meals?|lunch|refreshments|dinner provided)\b'), 'Food'),
    (_re(r'\bfellowships?\b'), 'Fellowship'),
    (_re(r'\bscholarships?\b'), 'Scholarship'),
    (_re(r'\b(?:sponsorships?|sponsored)\b(?! by)'), 'Sponsorship'),
    (_re(r'\bstipends?\b'), 'Stipend'),
    (_re(r'\bmentor(?:s|ship|ing)?\b'), 'Mentorship'),
    (
      _re(r'\b(?:internship (?:offers?|opportunit\w+)|ppos?|pre-placement)\b'),
      'Internship opportunity',
    ),
    (_re(r'\bnetworking\b'), 'Networking'),
    (_re(r'\be?-?certificates?\b'), 'Certificate'),
  ];

  List<String> support() {
    final name = nameAndPresenter.$1?.value;
    final found = <String, String>{};

    String? amountNear(String clause, RegExp words) {
      final at = words.firstMatch(clause);
      if (at == null) return null;
      // In "covers travel up to ₹5,000" the amount is not the fellowship's.
      bool isOthers(Match amount) {
        final isBefore = amount.start < at.start;
        final from = isBefore ? amount.end : at.end;
        final to = isBefore ? at.start : amount.start;
        return from < to &&
            _benefits.any(
              (other) =>
                  other.$1.pattern != words.pattern &&
                  _re(r'\btravel\b|' + other.$1.pattern)
                      .hasMatch(clause.substring(from, to)) &&
                  !words.pattern.contains('travel'),
            );
      }

      final amounts =
          _amount
              .allMatches(clause)
              .where((amount) => !isOthers(amount))
              .toList()
            ..sort(
              (a, b) => (a.start - at.start).abs() - (b.start - at.start).abs(),
            );
      return amounts.firstOrNull?[0]?.trim();
    }

    String condition(String clause) => _tentative.hasMatch(clause)
        ? ', not confirmed'
        : _limited.hasMatch(clause)
        ? ', for selected participants only'
        : _re(r'\bmembers\b').hasMatch(clause)
        ? ', for members'
        : '';

    final free = _re(
      r'\b(?:free|complimentary|waived?) (?:registration|entry|participation)|'
      r'(?:registration|entry|participation)(?: fees?)?(?: is| are|:)? '
      r'(?:completely |totally )?(?:free|waived|nil|complimentary)|'
      r'\bno (?:registration|entry|participation) fees?|fee waivers?|free of cost',
    );
    final fee = _re(r'\b(?:registration|entry|participation|course)? ?fees?\b');
    final prize = _re(r'\b(?:prizes?|cash rewards?|prize pool|winners?)\b');
    for (final clause in clauses) {
      if (free.hasMatch(clause)) {
        found.putIfAbsent('Registration', () => 'free${condition(clause)}');
      } else if (fee.hasMatch(clause)) {
        final amount = amountNear(clause, fee);
        if (amount != null) found.putIfAbsent('Registration fee', () => amount);
      }
      if (prize.hasMatch(clause)) {
        final amount = amountNear(clause, prize);
        if (amount != null) found.putIfAbsent('Prizes', () => amount);
      }
      for (final (words, label) in _benefits) {
        final match = words.firstMatch(clause);
        if (match == null) continue;
        // A later sentence can add the amount.
        final known = found[label];
        if (known != null && !known.startsWith('mentioned')) continue;
        // The title of a fellowship does not say that it pays one.
        if (name != null && clause.contains(name) && words.hasMatch(name)) {
          continue;
        }
        final before = clause.substring(
          match.start < 40 ? 0 : match.start - 40,
          match.start,
        );
        final after = clause.substring(match.end);
        final isDenied =
            _re(r'\b(?:no|without)\s+(?:\w+\s+){0,2}$').hasMatch(before) ||
            _re(r"^.{0,40}?\b(?:not|won't|own (?:cost|expense))\b")
                .hasMatch(after);
        final amount =
            {'Travel', 'Stipend', 'Fellowship', 'Scholarship'}.contains(label)
            ? amountNear(clause, words)
            : null;
        if (known != null && amount == null) continue;
        found[label] = isDenied
            ? 'not provided'
            : '${amount ?? 'mentioned'}${condition(clause)}';
      }
    }
    return [
      for (final MapEntry(key: label, value: value) in found.entries)
        '$label: $value',
    ];
  }

  static String? _short(String? text) => text == null || text.length <= 200
      ? text
      : '${text.substring(0, 197).trimRight()}...';
}

/// Finds out what each date is for, and settles the years.
class _DateReader {
  _DateReader(this.text, this.reader, this.today, this.category);

  final String text;
  final _Reader reader;
  final LocalDate today;
  final OpportunityCategory? category;

  static const _maxDates = 12;

  static final _letters = RegExp(r'\p{L}', unicode: true);
  static final _due = _re(
    r'\b(?:deadline|last (?:date|day)|due|clos(?:e|es|ing)|ends?|until|till|'
    r'before|by|apply|applications?)\b',
  );
  static final _opens = _re(
    r'\b(?:registrations?|applications?|submissions?|portal|nominations?)\b'
    r'.*\b(?:opens?|starts?|begins?|commences?)\b(?! (?:until|till|to|for|up ?to))',
  );
  static final _closes = _re(
    r'\b(?:clos\w+|ends?|last|deadline|until|till|before|due)\b',
  );
  static final _isHeld = _re(
    r'\b(?:held|conducted|organi[sz]ed|takes? place|hosted|scheduled|'
    r'(?:event|conference|workshop|hackathon|programme?|main) dates?)\b',
  );

  /// What the words next to a date say it is for.
  static (DateKind, String)? _kindOf(String words, {required bool isRange}) {
    bool has(String pattern) => _re(pattern).hasMatch(words);
    if (_opens.hasMatch(words) && !_closes.hasMatch(words) && !isRange) {
      return (DateKind.other, 'Registration opens');
    }
    if (_isHeld.hasMatch(words) &&
        !has(r'\b(?:deadline|last date|results?)\b')) {
      return (DateKind.event, DateKind.event.label);
    }
    if (has(r'\bshort-?list') && !has(r'\bresults?\b')) {
      return (DateKind.shortlisting, DateKind.shortlisting.label);
    }
    if (has(
      r'\bresults?\b|announc|declar|notif(?:y|ied|ication)|\bwinners?\b',
    )) {
      return has(r'acceptance|notif')
          ? (DateKind.result, 'Notification')
          : (DateKind.result, DateKind.result.label);
    }
    if (has(r'\bearly[- ]?bird')) {
      return (DateKind.other, 'Early-bird deadline');
    }
    if (has(r'\b(?:fellowship|scholarship|travel grant|financial aid)') &&
        _due.hasMatch(words)) {
      return (DateKind.fellowship, DateKind.fellowship.label);
    }
    if (has(r'\bcamera[- ]ready')) {
      return (DateKind.submission, 'Camera-ready paper');
    }
    if (has(r'\babstracts?\b')) {
      return (DateKind.submission, 'Abstract submission');
    }
    if (has(r'\b(?:papers?|manuscripts?)\b') &&
        has(r'submi|deadline|due|last date|before|by')) {
      return (DateKind.submission, 'Paper submission');
    }
    if (has(r'\bsubmi(?:t|ssion)')) {
      return (DateKind.submission, DateKind.submission.label);
    }
    if (has(
      r'\b(?:regist\w+|appl(?:y|ications?)|enrol\w*|last (?:date|day)|deadline|'
      r'clos(?:e|es|ing)|sign ?up|rsvp|due|nominations?)\b',
    )) {
      return (DateKind.registration, DateKind.registration.label);
    }
    if (has(r'\binterviews?\b')) return (DateKind.interview, 'Interview');
    final round = _re(
      r'\b(?:(?:round|phase|stage|level) ?(?:\d|[ivx]+\b)|(?:first|second|third|'
      r'final|semi-?final|quarter-?final|online|offline|mentoring|mentor) round|'
      r'semi-?finals?|quarter-?finals?|online (?:test|assessment)|prelims?)',
    ).firstMatch(words)?[0];
    if (round != null) {
      return (DateKind.round, round[0].toUpperCase() + round.substring(1));
    }
    if (has(r'\b(?:finale|finals|final (?:event|presentation))\b')) {
      return (DateKind.event, 'Final');
    }
    if (has(
      '\\b(?:$_eventNoun|event|finals?|finale|dates?|on|from|starts?|begins?|'
      'commenc\\w+|when|day|schedule|between|birthday)\\b',
    )) {
      return (DateKind.event, DateKind.event.label);
    }
    return null;
  }

  List<FoundDate> read() {
    final mentions = findDates(text);
    if (mentions.isEmpty) return const [];
    final contexts = [
      for (var i = 0; i < mentions.length; i++) _contextOf(mentions, i),
    ];

    // The event settles the years of the dates before and after it.
    final anchors = [
      for (final (i, c) in contexts.indexed)
        if (c.kind?.$1 == DateKind.event) mentions[i],
    ];
    final anchor =
        anchors.where((m) => (m.year ?? m.endYear) != null).firstOrNull ??
        anchors.firstOrNull;
    final known = mentions.where((m) => (m.year ?? m.endYear) != null);
    final anchorDate = anchor == null
        ? null
        : _settle(anchor, _reference(anchor, known.firstOrNull)).date;

    final dates = <FoundDate>[];
    for (final (i, mention) in mentions.indexed) {
      final context = contexts[i];
      final kind =
          context.kind ??
          (anchors.isEmpty && i == 0
              ? (DateKind.event, DateKind.event.label)
              : (DateKind.other, DateKind.other.label));
      final isBefore =
          kind.$1.isDeadline ||
          kind.$1 == DateKind.shortlisting ||
          kind.$2 == 'Registration opens' ||
          kind.$2 == 'Early-bird deadline';
      final settled = mention == anchor
          ? _settle(mention, _reference(mention, known.firstOrNull))
          : _settle(mention, (
              date: anchorDate ?? _plain(known.firstOrNull),
              isBefore: isBefore,
            ));
      final time = findTime(context.after) ?? findTime(context.before);
      final doubt =
          settled.doubt ??
          (context.kind == null
              ? 'The text does not say clearly what this date is for.'
              : null);
      // Registration "from 1 to 15 October" is due on the last day.
      final isDue = kind.$1.isDeadline && settled.end != null;
      dates.add(
        FoundDate(
          kind: kind.$1,
          title: kind.$2,
          date: isDue ? settled.end! : settled.date,
          endDate: isDue ? null : settled.end,
          time: time?.start,
          endTime: time?.end,
          source: context.source,
          doubt: doubt,
        ),
      );
    }
    return _check(_joinStartAndEnd(dates, contexts)).take(_maxDates).toList();
  }

  ({LocalDate? date, bool isBefore}) _reference(
    DateMention event,
    DateMention? known,
  ) => (
    date: known == event ? null : _plain(known),
    // An event comes after a deadline that has a year.
    isBefore: false,
  );

  static LocalDate? _plain(DateMention? m) =>
      m == null ? null : LocalDate((m.year ?? m.endYear)!, m.month, m.day);

  ({String before, String after, String source, (DateKind, String)? kind})
  _contextOf(List<DateMention> mentions, int index) {
    final mention = mentions[index];
    var start = 0;
    var end = text.length;
    for (final match in _breaks.allMatches(text)) {
      if (match.end <= mention.from) start = match.end;
      if (match.start >= mention.to) {
        end = match.start;
        break;
      }
    }
    final previous = index == 0 ? null : mentions[index - 1];
    final next = index + 1 < mentions.length ? mentions[index + 1] : null;
    final isFirst = previous == null || previous.to <= start;
    final before = text.substring(isFirst ? start : previous.to, mention.from);
    final after = text.substring(
      mention.to,
      next != null && next.from < end ? next.from : end,
    );

    // In "15 Oct: registration closes, 2 Nov: finals" the words follow.
    final firstHere = mentions.firstWhere((m) => m.from >= start);
    final isDateFirst =
        !_letters.hasMatch(
          text
              .substring(start, firstHere.from)
              .replaceAll(
                _re(
                  r'\b(?:on|from|(?:mon|tues|wednes|thurs|fri|satur|sun)day)\b',
                ),
                '',
              ),
        ) &&
        _letters.hasMatch(after);

    final isRange = mention.isRange;
    final kind = isDateFirst
        ? _kindOf(after, isRange: isRange)
        : _kindOf(before, isRange: isRange) ??
              _kindOf(after, isRange: isRange) ??
              _headingKind(start, isRange: isRange);
    return (
      before: isDateFirst ? '' : before,
      after: after,
      source: text.substring(start, end).trim(),
      kind: kind,
    );
  }

  /// "Registration deadline" on the line above the date.
  (DateKind, String)? _headingKind(int start, {required bool isRange}) {
    final above = text.substring(0, start).trimRight().split('\n').last;
    return above.length > 60 || findDates(above).isNotEmpty
        ? null
        : _kindOf(above, isRange: isRange);
  }

  /// Completes a date without a year, and says so.
  ({LocalDate date, LocalDate? end, String? doubt}) _settle(
    DateMention m,
    ({LocalDate? date, bool isBefore}) near,
  ) {
    String? doubt;
    var year = m.year;
    if (year == null && m.endYear != null) {
      // "28 December to 2 January 2027" starts in 2026.
      final wraps = (m.month, m.day).isAfter((m.endMonth!, m.endDay!));
      year = m.endYear! - (wraps ? 1 : 0);
    }
    if (year == null) {
      final reference = near.date;
      if (reference != null) {
        year = _nearest(m, reference, isBefore: near.isBefore);
        doubt = 'The year is not in the text. $year fits the other dates.';
      } else {
        final byWeekday = [
          for (final y in [today.year, today.year + 1])
            if (_valid(y, m) case final date?
                when date >= today && date.weekday == m.weekday)
              y,
        ];
        year =
            byWeekday.firstOrNull ??
            [
              for (var y = today.year; y < today.year + 5; y++)
                if (_valid(y, m) case final date? when date >= today) y,
            ].first;
        if (byWeekday.isEmpty) {
          doubt = 'The year is not in the text. Check that it is $year.';
        }
      }
    }
    final date = _valid(year, m) ?? LocalDate(year, m.month, m.day);
    LocalDate? end;
    if (m.isRange) {
      end = LocalDate(m.endYear ?? year, m.endMonth!, m.endDay!);
      if (end < date && m.endYear == null) {
        end = LocalDate(year + 1, m.endMonth!, m.endDay!);
      }
      if (end < date) {
        end = null;
        doubt = 'The last day in the text is before the first day.';
      }
    }
    if (m.isOrderUnclear) {
      doubt = 'Read as day/month. Check that it is not month/day.';
    }
    if (doubt == null && m.weekday != null && m.weekday != date.weekday) {
      doubt = 'The day of the week in the text does not match this date.';
    }
    return (date: date, end: end, doubt: doubt);
  }

  static LocalDate? _valid(int year, DateMention m) {
    final date = LocalDate(year, m.month, m.day);
    return date.month == m.month ? date : null;
  }

  static int _nearest(
    DateMention m,
    LocalDate reference, {
    required bool isBefore,
  }) {
    final years = [
      for (final y in [reference.year - 1, reference.year, reference.year + 1])
        if (_valid(y, m) case final date?) (y, date),
    ];
    if (isBefore) {
      return years
          .lastWhere((c) => c.$2 <= reference, orElse: () => years.first)
          .$1;
    }
    years.sort(
      (a, b) =>
          a.$2.daysUntil(reference).abs() - b.$2.daysUntil(reference).abs(),
    );
    return years.first.$1;
  }

  /// "Start date: 2 January" and "End date: 6 January" are one event.
  static List<FoundDate> _joinStartAndEnd(
    List<FoundDate> dates,
    List<
      ({String before, String after, String source, (DateKind, String)? kind})
    >
    contexts,
  ) {
    final ends = _re(r'^\W*(?:event )?(?:ends?|end date|to)\b');
    final joined = <FoundDate>[];
    for (final (i, date) in dates.indexed) {
      final last = joined.lastOrNull;
      if (last != null &&
          last.kind == DateKind.event &&
          last.endDate == null &&
          date.date > last.date &&
          ends.hasMatch(contexts[i].before) &&
          !_re('regist|appl|submi').hasMatch(contexts[i].before)) {
        joined.last = FoundDate(
          kind: last.kind,
          title: last.title,
          date: last.date,
          endDate: date.date,
          time: last.time,
          source: '${last.source} … ${date.source}',
          doubt: last.doubt ?? date.doubt,
        );
      } else {
        joined.add(date);
      }
    }
    return joined;
  }

  /// Removes repeats, and marks dates that contradict each other.
  List<FoundDate> _check(List<FoundDate> all) {
    var dates = <FoundDate>[];
    for (final date in all) {
      final same = dates.indexWhere(
        (d) => d.kind == date.kind && d.date == date.date,
      );
      if (same < 0) {
        dates.add(date);
      } else if (dates[same].time == null && date.time != null) {
        dates[same] = dates[same].copyWith(
          time: date.time,
          endTime: date.endTime,
        );
      }
    }
    // Applying for a fellowship is how one registers for it.
    if ({
          OpportunityCategory.fellowship,
          OpportunityCategory.scholarship,
        }.contains(category) &&
        !dates.any((d) => d.kind == DateKind.registration)) {
      dates = [
        for (final d in dates)
          d.kind == DateKind.fellowship
              ? d.copyWith(
                  kind: DateKind.registration,
                  title: 'Application deadline',
                )
              : d,
      ];
    }

    final event = dates.where((d) => d.kind == DateKind.event).firstOrNull;
    if (event != null && event.time == null) {
      final time = findTime(_timeLine() ?? '');
      if (time != null) {
        dates[dates.indexOf(event)] = event.copyWith(
          time: time.start,
          endTime: time.end,
        );
      }
    }
    const single = {DateKind.registration, DateKind.fellowship, DateKind.event};
    return [
      for (final d in dates)
        if (single.contains(d.kind) &&
            dates.where((o) => o.kind == d.kind).length > 1)
          d.copyWith(
            doubt:
                'The text gives more than one date for this. Keep the right '
                'one.',
          )
        else if (event != null &&
            d.kind.isDeadline &&
            d.title != 'Camera-ready paper' &&
            d.date > (event.endDate ?? event.date))
          d.copyWith(doubt: 'This is after the event. Check both dates.')
        else if (d.doubt == null && d.date < today)
          d.copyWith(doubt: 'This date has passed.')
        else
          d,
    ];
  }

  /// "Time: 10 am to 4 pm" on a line of its own.
  String? _timeLine() => RegExp(
    r'^\W*(?:time|timings?)\b.*$',
    caseSensitive: false,
    multiLine: true,
  ).firstMatch(text)?[0];
}

extension on (int, int) {
  bool isAfter((int, int) other) =>
      $1 > other.$1 || ($1 == other.$1 && $2 > other.$2);
}
