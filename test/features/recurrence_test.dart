import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/features/events/domain/event_enums.dart';
import 'package:productivity_app/features/events/domain/recurrence_rule.dart';

import '../support/fixtures.dart';

void main() {
  List<String> between(RecurrenceRule rule, String from, String to) => [
    for (final date in rule.between(d(from), d(to))) '$date',
  ];

  test('a single event occurs once', () {
    final rule = RecurrenceRule(start: d('2026-03-05'));
    expect(between(rule, '2026-01-01', '2026-12-31'), ['2026-03-05']);
    expect(between(rule, '2026-03-06', '2026-12-31'), isEmpty);
    expect(rule.nextOnOrAfter(d('2026-03-05')), d('2026-03-05'));
    expect(rule.nextOnOrAfter(d('2026-03-06')), isNull);
  });

  test('yearly birthdays from long ago', () {
    final rule = RecurrenceRule(
      start: d('1955-07-14'),
      recurrence: Recurrence.yearly,
    );
    expect(rule.nextOnOrAfter(d('2026-07-14')), d('2026-07-14'));
    expect(rule.nextOnOrAfter(d('2026-07-15')), d('2027-07-14'));
    expect(between(rule, '1950-01-01', '1956-12-31'), [
      '1955-07-14',
      '1956-07-14',
    ]);
  });

  test('29 February follows the chosen rule in other years', () {
    RecurrenceRule rule(LeapDayRule leap) => RecurrenceRule(
      start: d('2004-02-29'),
      recurrence: Recurrence.yearly,
      leapDayRule: leap,
    );
    expect(between(rule(LeapDayRule.feb28), '2027-01-01', '2028-12-31'), [
      '2027-02-28',
      '2028-02-29',
    ]);
    expect(between(rule(LeapDayRule.mar1), '2027-01-01', '2028-12-31'), [
      '2027-03-01',
      '2028-02-29',
    ]);
    // The day before the shifted date must not skip to the next year.
    expect(
      rule(LeapDayRule.mar1).nextOnOrAfter(d('2027-02-28')),
      d('2027-03-01'),
    );
    expect(
      rule(LeapDayRule.feb28).nextOnOrAfter(d('2027-03-01')),
      d('2028-02-29'),
    );
  });

  test('monthly on the 31st uses the last day of shorter months', () {
    final rule = RecurrenceRule(
      start: d('2026-01-31'),
      recurrence: Recurrence.monthly,
    );
    expect(between(rule, '2026-01-01', '2026-05-31'), [
      '2026-01-31',
      '2026-02-28',
      '2026-03-31',
      '2026-04-30',
      '2026-05-31',
    ]);
  });

  test('intervals count from the start', () {
    final everyThirdDay = RecurrenceRule(
      start: d('2026-03-01'),
      recurrence: Recurrence.daily,
      interval: 3,
    );
    expect(between(everyThirdDay, '2026-03-05', '2026-03-12'), [
      '2026-03-07',
      '2026-03-10',
    ]);
    final everyFourYears = RecurrenceRule(
      start: d('2020-01-01'),
      recurrence: Recurrence.yearly,
      interval: 4,
    );
    expect(everyFourYears.nextOnOrAfter(d('2026-01-01')), d('2028-01-01'));
  });

  test('weekly on several days, every second week', () {
    final rule = RecurrenceRule(
      start: d('2026-03-04'), // a Wednesday
      recurrence: Recurrence.weekly,
      interval: 2,
      weekdays: 1 | 1 << 2 | 1 << 4, // Monday, Wednesday, Friday
    );
    expect(between(rule, '2026-03-01', '2026-03-31'), [
      '2026-03-04',
      '2026-03-06',
      '2026-03-16',
      '2026-03-18',
      '2026-03-20',
      '2026-03-30',
    ]);
  });

  test('weekly without days repeats on the weekday of the start', () {
    final rule = RecurrenceRule(
      start: d('2026-03-08'), // a Sunday
      recurrence: Recurrence.weekly,
    );
    expect(between(rule, '2026-03-09', '2026-03-22'), [
      '2026-03-15',
      '2026-03-22',
    ]);
  });

  test('the end date is included, and nothing follows it', () {
    final rule = RecurrenceRule(
      start: d('2026-03-01'),
      recurrence: Recurrence.daily,
      until: d('2026-03-03'),
    );
    expect(between(rule, '2026-03-02', '2026-04-01'), [
      '2026-03-02',
      '2026-03-03',
    ]);
    expect(rule.nextOnOrAfter(d('2026-03-04')), isNull);
  });
}
