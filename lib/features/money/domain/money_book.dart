import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import 'money_category.dart';

/// All entries and monthly balances, and everything calculated from them.
@immutable
class MoneyBook {
  const MoneyBook({this.entries = const [], this.openings = const {}});

  /// Newest first.
  final List<MoneyEntry> entries;

  /// What was in the account at the start of a month, by its first day.
  final Map<LocalDate, int> openings;

  bool get isEmpty => entries.isEmpty && openings.isEmpty;

  /// The first month that has anything in it.
  LocalDate? get firstMonth {
    final months = [
      ...openings.keys,
      if (entries.isNotEmpty) entries.last.date.firstOfMonth,
    ]..sort();
    return months.firstOrNull;
  }

  MonthMoney month(LocalDate day) {
    final month = day.firstOfMonth;
    return MonthMoney(
      month: month,
      opening: openings[month],
      totals: MoneyTotals.of(within(month, month.addMonths(1).addDays(-1))),
    );
  }

  /// Entries from [from] to [to], both included.
  Iterable<MoneyEntry> within(LocalDate from, LocalDate to) =>
      entries.where((e) => e.date >= from && e.date <= to);

  /// What the entries say should be in the account when [day]'s month begins.
  /// Null if the month before has no balance.
  int? expectedOpening(LocalDate day) =>
      month(day.firstOfMonth.addMonths(-1)).balance;

  /// Money that left the account during [day]'s month without an entry.
  /// Negative if more arrived than was entered. Null while it is not known.
  int? unrecorded(LocalDate day) {
    final next = openings[day.firstOfMonth.addMonths(1)];
    final balance = month(day).balance;
    return next == null || balance == null ? null : balance - next;
  }
}

/// Sums over any set of entries.
@immutable
class MoneyTotals {
  const MoneyTotals._(this.entries, this.received, this.spent, this._sums);

  factory MoneyTotals.of(Iterable<MoneyEntry> source) {
    final entries = source.toList();
    final sums = <MoneyCategory, int>{};
    var received = 0;
    var spent = 0;
    for (final entry in entries) {
      sums.update(
        entry.category,
        (sum) => sum + entry.amount,
        ifAbsent: () => entry.amount,
      );
      if (entry.category.isIncome) {
        received += entry.amount;
      } else {
        spent += entry.amount;
      }
    }
    return MoneyTotals._(entries, received, spent, sums);
  }

  final List<MoneyEntry> entries;
  final int received;
  final int spent;
  final Map<MoneyCategory, int> _sums;

  int sumOf(MoneyCategory category) => _sums[category] ?? 0;

  int total({required bool income}) => income ? received : spent;

  /// Categories with entries, largest first.
  List<({MoneyCategory category, int amount})> byCategory({
    required bool income,
  }) =>
      [
        for (final MapEntry(:key, :value) in _sums.entries)
          if (key.isIncome == income) (category: key, amount: value),
      ]..sort(
        (a, b) => b.amount != a.amount
            ? b.amount.compareTo(a.amount)
            : a.category.index - b.category.index,
      );
}

@immutable
class MonthMoney {
  const MonthMoney({
    required this.month,
    required this.opening,
    required this.totals,
  });

  final LocalDate month;

  /// Null until the user has entered it.
  final int? opening;
  final MoneyTotals totals;

  /// What is left, or was left at the end of the month.
  int? get balance =>
      opening == null ? null : opening! + totals.received - totals.spent;

  /// How much can be spent per day from [today] to the end of the month, today
  /// included, without going over [limit] or below zero in the account. Null
  /// in other months, and once nothing is left.
  int? perDay(int limit, LocalDate today) {
    final left = math.min(limit - totals.spent, balance ?? limit);
    if (today.firstOfMonth != month || left <= 0) return null;
    return left ~/ (month.daysInMonth - today.day + 1);
  }
}
