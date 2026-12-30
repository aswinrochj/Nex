import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/ids.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/money_book.dart';
import '../domain/money_category.dart';

abstract interface class MoneyRepository {
  Stream<MoneyBook> watch();
  Future<MoneyBook> read();
  Future<MoneyEntry?> find(String id);
  Future<void> save(MoneyEntry entry);
  Future<void> delete(String id);

  /// Records what was in the account when [month] began.
  Future<void> setOpening(LocalDate month, int amount);

  /// Records what is in the account now. The first time in a month, the start
  /// of the month is worked out from it. After that, the difference to the
  /// entries becomes an entry of its own, so that the report stays right.
  Future<void> setCurrent(int amount);
}

class DriftMoneyRepository implements MoneyRepository {
  DriftMoneyRepository(this._db, this._now);

  static const correctionNote = 'Balance correction';

  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<MoneyBook> watch() =>
      _db.watchTables([_db.moneyEntries, _db.monthlyBalances], read);

  @override
  Future<MoneyBook> read() async {
    final entries = _db.select(_db.moneyEntries)
      ..orderBy([
        (t) => OrderingTerm.desc(t.date),
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return MoneyBook(
      entries: await entries.get(),
      openings: {
        for (final row in await _db.select(_db.monthlyBalances).get())
          row.month: row.amount,
      },
    );
  }

  @override
  Future<MoneyEntry?> find(String id) => (_db.select(
    _db.moneyEntries,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  @override
  Future<void> save(MoneyEntry entry) =>
      _db.upsert(_db.moneyEntries, entry.copyWith(updatedAt: _now()));

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.moneyEntries)..where((t) => t.id.equals(id))).go();

  @override
  Future<void> setOpening(LocalDate month, int amount) => _db.upsert(
    _db.monthlyBalances,
    MonthlyBalance(month: month.firstOfMonth, amount: amount),
  );

  @override
  Future<void> setCurrent(int amount) => _db.transaction(() async {
    final now = _now();
    final today = LocalDate.of(now);
    final month = (await read()).month(today);
    final balance = month.balance;
    if (balance == null) {
      final MoneyTotals(:received, :spent) = month.totals;
      return setOpening(today, amount - received + spent);
    }
    final difference = amount - balance;
    if (difference == 0) return;
    await save(
      MoneyEntry(
        id: newId(),
        amount: difference.abs(),
        category: difference > 0
            ? MoneyCategory.otherReceived
            : MoneyCategory.otherSpent,
        date: today,
        note: correctionNote,
        createdAt: now,
        updatedAt: now,
      ),
    );
  });
}

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) => DriftMoneyRepository(
    ref.watch(databaseProvider),
    ref.watch(clockProvider),
  ),
);

final moneyBookProvider = StreamProvider.autoDispose<MoneyBook>(
  (ref) => ref.watch(moneyRepositoryProvider).watch(),
);

/// The month whose balance the app should ask for now, if any. Only people
/// who use the Money section are asked, and once a month.
final balanceQuestionProvider = Provider.autoDispose<LocalDate?>((ref) {
  final settings = ref.watch(settingsProvider);
  final month = ref.watch(todayProvider).firstOfMonth;
  final book = ref.watch(moneyBookProvider).value;
  final asks =
      settings.money.asksMonthly &&
      settings.moneyAskedIn != month &&
      book != null &&
      !book.isEmpty &&
      book.openings[month] == null;
  return asks ? month : null;
});
