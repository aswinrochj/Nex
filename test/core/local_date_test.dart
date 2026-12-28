import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/core/domain/local_date.dart';
import 'package:productivity_app/core/domain/record_ref.dart';
import 'package:productivity_app/core/utilities/formats.dart';
import 'package:productivity_app/core/utilities/validators.dart';

import '../support/fixtures.dart';

void main() {
  test('dates round-trip through text', () {
    for (final text in ['2026-03-05', '2024-02-29', '1999-12-31']) {
      expect(LocalDate.parse(text).toString(), text);
    }
  });

  test('impossible dates and times are rejected', () {
    for (final text in ['2026-02-30', '2025-02-29', '2026-3-5', '', 'x']) {
      expect(() => LocalDate.parse(text), throwsFormatException, reason: text);
    }
    for (final text in ['24:00', '9:00', '12:60', '']) {
      expect(() => LocalTime.parse(text), throwsFormatException, reason: text);
    }
  });

  test('adding months stops at the end of shorter months', () {
    expect(d('2026-01-31').addMonths(1), d('2026-02-28'));
    expect(d('2026-12-31').addMonths(2), d('2027-02-28'));
    expect(d('2026-03-31').addMonths(-1), d('2026-02-28'));
  });

  test('day arithmetic crosses years and leap days', () {
    expect(d('2024-02-28').addDays(1), d('2024-02-29'));
    expect(d('2025-12-31').addDays(1), d('2026-01-01'));
    expect(d('2026-01-01').daysUntil(d('2027-01-01')), 365);
    expect(d('2026-03-05').startOfWeek, d('2026-03-02'));
  });

  test('relative dates', () {
    final today = d('2026-03-05');
    expect(formatRelative(today, today), 'Today');
    expect(formatRelative(d('2026-03-06'), today), 'Tomorrow');
    expect(formatRelative(d('2026-03-04'), today), 'Yesterday');
    expect(formatRelative(d('2026-03-09'), today), 'In 4 days');
    expect(formatRelative(d('2026-03-01'), today), '4 days ago');
    expect(formatRelative(d('2026-06-01'), today), '1 Jun 2026');
  });

  test('only web addresses are accepted as links', () {
    expect(parseWebUrl('example.com/a').toString(), 'https://example.com/a');
    expect(parseWebUrl('http://example.com'), isNotNull);
    for (final bad in [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'intent://x.y#Intent;end',
      'tel:123',
      'hello',
      'two words.com',
    ]) {
      expect(parseWebUrl(bad), isNull, reason: bad);
    }
  });

  test('record references round-trip, and garbage is ignored', () {
    const ref = RecordRef(RecordType.event, 'abc');
    expect(RecordRef.tryParse('$ref'), ref);
    for (final bad in [null, '', 'event', 'nope:1', 'a:b:c']) {
      expect(RecordRef.tryParse(bad), isNull);
    }
  });
}
