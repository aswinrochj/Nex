import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/local_date.dart';
import 'money_amount.dart';
import 'money_book.dart';

enum ReportRange {
  month('Month'),
  year('Year'),
  all('All time');

  const ReportRange(this.label);
  final String label;
}

typedef MonthTotal = ({LocalDate month, int amount});

/// What the report screen shows for one period.
@immutable
class MoneyReport {
  const MoneyReport._({
    required this.title,
    required this.totals,
    required this.opening,
    required this.closing,
    required this.isRunning,
    required this._from,
    required this._to,
  });

  /// [day] picks the month or the year. Nothing after [today]'s month counts.
  factory MoneyReport.of(
    MoneyBook book, {
    required ReportRange range,
    required LocalDate day,
    required LocalDate today,
  }) {
    final thisMonth = today.firstOfMonth;
    final (from, to) = switch (range) {
      ReportRange.month => (day.firstOfMonth, day.firstOfMonth),
      ReportRange.year => (
        LocalDate(day.year, 1, 1),
        day.year == today.year ? thisMonth : LocalDate(day.year, 12, 1),
      ),
      ReportRange.all => (book.firstMonth ?? thisMonth, thisMonth),
    };
    return MoneyReport._(
      title: switch (range) {
        ReportRange.month => formatMonth(from),
        ReportRange.year => '${day.year}',
        ReportRange.all => 'All time',
      },
      totals: MoneyTotals.of(book.within(from, to.addMonths(1).addDays(-1))),
      opening: book.openings[from],
      closing: book.month(to).balance,
      isRunning: to == thisMonth,
      from: from,
      to: to,
    );
  }

  final String title;
  final MoneyTotals totals;

  /// The balance at the start and at the end. Null if it was not entered.
  final int? opening;
  final int? closing;

  /// What left the account without an entry, so that the balances add up.
  /// Negative if more arrived than was entered. Zero if it is not known.
  int get unrecorded => opening == null || closing == null
      ? 0
      : opening! + totals.received - totals.spent - closing!;

  /// Whether the period reaches into the current month.
  final bool isRunning;

  final LocalDate _from;
  final LocalDate _to;

  /// Totals of the last twelve months of the period, oldest first.
  List<MonthTotal> byMonth({required bool income}) {
    final sums = <LocalDate, int>{};
    for (final entry in totals.entries) {
      if (entry.category.isIncome != income) continue;
      sums.update(
        entry.date.firstOfMonth,
        (sum) => sum + entry.amount,
        ifAbsent: () => entry.amount,
      );
    }
    final earliest = _to.addMonths(-11);
    return [
      for (
        var month = _from > earliest ? _from : earliest;
        month <= _to;
        month = month.addMonths(1)
      )
        (month: month, amount: sums[month] ?? 0),
    ];
  }
}

String formatMonth(LocalDate month) => DateFormat('MMMM y').format(month.at());

/// "42%", or "<1%" for a small part that is not nothing.
String formatShare(int amount, int total) {
  final percent = amount * 100 / total;
  return percent < 1 ? '<1%' : '${percent.round()}%';
}

/// The entries of [totals] as a file for spreadsheet apps, oldest first.
String moneyCsv(MoneyTotals totals) {
  final rows = [
    ['Date', 'Type', 'Category', 'What for', 'Amount'],
    for (final entry in totals.entries.reversed)
      [
        '${entry.date}',
        entry.category.isIncome ? 'Received' : 'Spent',
        entry.category.label,
        entry.note ?? '',
        amountForInput(entry.amount),
      ],
  ];
  return [for (final row in rows) '${row.map(_cell).join(',')}\r\n'].join();
}

String _cell(String text) {
  // Spreadsheet apps would run a text that starts like this as a formula.
  final safe = text.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$text" : text;
  return safe.contains(RegExp('[",\r\n]'))
      ? '"${safe.replaceAll('"', '""')}"'
      : safe;
}
