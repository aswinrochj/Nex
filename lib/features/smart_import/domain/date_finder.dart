import '../../../core/domain/local_date.dart';

/// A date as written, before its year is settled.
class DateMention {
  DateMention({
    required this.from,
    required this.to,
    required this.month,
    required this.day,
    this.year,
    this.endMonth,
    this.endDay,
    this.endYear,
    this.weekday,
    this.isOrderUnclear = false,
  });

  /// Where it is in the text.
  final int from;
  final int to;

  final int? year;
  final int month;
  final int day;
  final int? endYear;
  final int? endMonth;
  final int? endDay;

  /// 1 is Monday, if the text names the day of the week.
  final int? weekday;

  /// 05/04 can be 5 April or 4 May.
  final bool isOrderUnclear;

  bool get isRange => endDay != null;
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];
const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

const _month =
    r'(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|june?|july?|'
    r'aug(?:ust)?|sep(?:t(?:ember)?)?|oct(?:ober)?|nov(?:ember)?|'
    r'dec(?:ember)?)\b';
const _day = r'(\d{1,2})(?: ?(?:st|nd|rd|th)\b)?';
const _year = "(?:[ \\-/.,]*(20\\d{2})\\b|[ ,]*'(\\d{2})\\b)?";
const _to = r' *(?:-|–|—|&|\b(?:to|till|until|through|and)\b) *';
const _weekday = r'(mon|tue|wed|thu|fri|sat|sun)(?:s|nes|rs|ur)?(?:day)?\b\.?';

// "Round 2 - 15 March" is one date, not a range from the 2nd to the 15th.
const _notNumbered =
    r'(?<!\b(?:round|phase|day|stage|level|week|part|no|session) *)(?<![\d/.:])';

RegExp _pattern(String source) => RegExp(source, caseSensitive: false);

final _iso = _pattern(r'\b(20\d{2})[-/.](\d{1,2})[-/.](\d{1,2})\b');
final _numeric = _pattern(
  r'(?<![\d/.\-])(\d{1,2})([-/.])(\d{1,2})\2(20\d{2}|\d{2})\b(?![-/.]\d)',
);
final _daysThenMonth = _pattern(
  '$_notNumbered$_day$_to$_day[ \\-/.,]*(?:of +)?$_month$_year',
);
final _monthThenDays = _pattern(
  '\\b$_month[ \\-/.,]*$_day$_to$_day(?!\\d|:\\d| *(?:am|pm)\\b| *$_month)'
  '$_year',
);
final _dayThenMonth = _pattern(
  '(?<![\\d/.:])$_day[ \\-/.,]*(?:of +)?$_month$_year',
);
final _monthThenDay = _pattern('\\b$_month[ \\-/.,]*$_day(?!\\d|:\\d)$_year');

final _weekdayBefore = _pattern('\\b$_weekday[ ,(]*(?:the +)?\$');
final _weekdayAfter = _pattern('^[ ,(]*$_weekday');
final _joinsRange = _pattern(
  '^[ ,(]*(?:$_weekday)?[ ,)]*(?:to|till|until|through|-|–|—)'
  '[ ,(]*(?:$_weekday)?[ ,)]*\$',
);

int _monthNumber(String name) =>
    _months.indexOf(name.substring(0, 3).toLowerCase()) + 1;

bool _exists(int? year, int month, int day) =>
    month >= 1 &&
    month <= 12 &&
    day >= 1 &&
    // 2028 has a 29 February.
    day <= LocalDate(year ?? 2028, month, 1).daysInMonth;

/// Finds every date in [text], in order. Dates that do not exist are ignored.
/// Expects plain spaces: a date never continues on the next line.
List<DateMention> findDates(String text) {
  final found = <DateMention>[];

  void add(
    Match match, {
    required int? year,
    required int month,
    required int day,
    int? endDay,
    bool isOrderUnclear = false,
  }) {
    final overlaps = found.any((m) => match.start < m.to && m.from < match.end);
    if (overlaps || !_exists(year, month, day)) return;
    if (endDay != null && !_exists(year, month, endDay)) return;
    final before = text.substring(
      match.start < 16 ? 0 : match.start - 16,
      match.start,
    );
    final day_ =
        _weekdayBefore.firstMatch(before)?[1] ??
        _weekdayAfter.firstMatch(text.substring(match.end))?[1];
    found.add(
      DateMention(
        from: match.start,
        to: match.end,
        year: year,
        month: month,
        day: day,
        endYear: endDay == null ? null : year,
        endMonth: endDay == null ? null : month,
        endDay: endDay,
        weekday: day_ == null
            ? null
            : _weekdays.indexOf(day_.toLowerCase()) + 1,
        isOrderUnclear: isOrderUnclear,
      ),
    );
  }

  int? yearOf(String? full, String? short) => full != null
      ? int.parse(full)
      : short != null
      ? 2000 + int.parse(short)
      : null;

  // "Teams of 3 may participate" is not a date in May.
  bool isVerb(String month, int? year) => month == 'may' && year == null;

  for (final m in _iso.allMatches(text)) {
    add(
      m,
      year: int.parse(m[1]!),
      month: int.parse(m[2]!),
      day: int.parse(m[3]!),
    );
  }
  for (final m in _numeric.allMatches(text)) {
    final (a, b) = (int.parse(m[1]!), int.parse(m[3]!));
    final year = m[4]!.length == 4 ? int.parse(m[4]!) : 2000 + int.parse(m[4]!);
    // Day first, as in India, unless that is impossible.
    final monthFirst = b > 12;
    add(
      m,
      year: year,
      month: monthFirst ? a : b,
      day: monthFirst ? b : a,
      isOrderUnclear: a <= 12 && b <= 12 && a != b,
    );
  }
  for (final m in _daysThenMonth.allMatches(text)) {
    final (first, last) = (int.parse(m[1]!), int.parse(m[2]!));
    final year = yearOf(m[4], m[5]);
    if (first >= last || isVerb(m[3]!, year)) continue;
    add(m, year: year, month: _monthNumber(m[3]!), day: first, endDay: last);
  }
  for (final m in _monthThenDays.allMatches(text)) {
    final (first, last) = (int.parse(m[2]!), int.parse(m[3]!));
    final year = yearOf(m[5], m[6]);
    if (first >= last || isVerb(m[1]!, year)) continue;
    add(m, year: year, month: _monthNumber(m[1]!), day: first, endDay: last);
  }
  for (final m in _dayThenMonth.allMatches(text)) {
    final year = yearOf(m[3], m[4]);
    if (isVerb(m[2]!, year)) continue;
    add(m, year: year, month: _monthNumber(m[2]!), day: int.parse(m[1]!));
  }
  for (final m in _monthThenDay.allMatches(text)) {
    final year = yearOf(m[3], m[4]);
    if (isVerb(m[1]!, year)) continue;
    add(m, year: year, month: _monthNumber(m[1]!), day: int.parse(m[2]!));
  }
  found.sort((a, b) => a.from - b.from);
  return _joinRanges(text, found);
}

/// Turns "2 January to 6 January 2027" into one range.
List<DateMention> _joinRanges(String text, List<DateMention> dates) {
  final joined = <DateMention>[];
  for (final next in dates) {
    final last = joined.lastOrNull;
    if (last != null && !last.isRange && !next.isRange) {
      final gap = text.substring(last.to, next.from);
      final isBetween =
          gap.trim().toLowerCase() == 'and' &&
          text
              .substring(0, last.from)
              .trimRight()
              .toLowerCase()
              .endsWith('between');
      if (isBetween || _joinsRange.hasMatch(gap)) {
        joined.last = DateMention(
          from: last.from,
          to: next.to,
          year: last.year,
          month: last.month,
          day: last.day,
          endYear: next.year,
          endMonth: next.month,
          endDay: next.day,
          weekday: last.weekday,
          isOrderUnclear: last.isOrderUnclear || next.isOrderUnclear,
        );
        continue;
      }
    }
    joined.add(next);
  }
  return joined;
}

typedef TimeSpan = ({LocalTime start, LocalTime? end});

const _clock = r'(\d{1,2})(?:[:.](\d{2}))? *(am|pm)?';
final _times = _pattern(
  '(?<![\\d:./])$_clock(?:$_to$_clock)?(?![\\d:/]|\\.\\d)\\b',
);

/// The first time of day in [text], such as "10 am to 4 pm" or "17:30".
TimeSpan? findTime(String text) {
  for (final m in _times.allMatches(text)) {
    final startHalf = m[3]?.toLowerCase();
    final endHalf = m[6]?.toLowerCase();
    // A bare number is not a time.
    final isStart = startHalf != null || (m[2] != null && m[0]!.contains(':'));
    final hasEnd = m[4] != null && (endHalf != null || m[5] != null);
    if (!isStart && !(hasEnd && endHalf != null)) continue;

    final end = hasEnd ? _time(m[4]!, m[5], endHalf) : null;
    var start = _time(m[1]!, m[2], startHalf ?? (hasEnd ? endHalf : null));
    if (startHalf == null && start != null && end != null) {
      // "10 to 4 pm" starts in the morning.
      if (start.compareTo(end) >= 0) start = _time(m[1]!, m[2], 'am');
    }
    if (start == null) continue;
    return (
      start: start,
      end: end != null && end.compareTo(start) > 0 ? end : null,
    );
  }
  return null;
}

LocalTime? _time(String hours, String? minutes, String? half) {
  var hour = int.parse(hours);
  final minute = int.parse(minutes ?? '0');
  if (half != null && hour > 12) half = null;
  if (half == 'pm' && hour < 12) hour += 12;
  if (half == 'am' && hour == 12) hour = 0;
  return hour > 23 || minute > 59 ? null : LocalTime(hour, minute);
}
