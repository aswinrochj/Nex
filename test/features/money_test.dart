import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:productivity_app/app/routes.dart';
import 'package:productivity_app/core/backup/backup_codec.dart';
import 'package:productivity_app/features/money/data/money_repository.dart';
import 'package:productivity_app/features/money/domain/money_amount.dart';
import 'package:productivity_app/features/money/domain/money_category.dart';
import 'package:productivity_app/features/money/domain/money_report.dart';
import 'package:productivity_app/features/money/domain/money_settings.dart';

import '../support/fixtures.dart';
import '../support/sample_data.dart';

void main() {
  group('amounts', () {
    test('are read exactly', () {
      expect(parseAmount('250'), 25000);
      expect(parseAmount('99.5'), 9950);
      expect(parseAmount('0.07'), 7);
      expect(parseAmount(' 1,250.50 '), 125050);
      expect(parseAmount('1,20,000'), 12000000);
      expect(parseAmount('-40', allowNegative: true), -4000);
    });

    test('that are unclear are refused', () {
      for (final text in [
        '',
        '.',
        'abc',
        '12,50',
        '1.234',
        '1.2.3',
        '-40',
        '1e5',
        '99999999999',
      ]) {
        expect(parseAmount(text), isNull, reason: text);
      }
    });

    test('can be edited without changing', () {
      for (final amount in [1, 10, 99, 100, 12345, 5000000, -250, maxAmount]) {
        expect(
          parseAmount(amountForInput(amount), allowNegative: true),
          amount,
        );
      }
    });

    test('are shown the way the currency is written', () {
      expect(Currency.inr.format(12000000), '₹1,20,000');
      expect(Currency.inr.format(9950), '₹99.50');
      expect(Currency.usd.format(12000000), r'$120,000');
      expect(Currency.inr.format(-5000), '-₹50');
    });
  });

  group('a month', () {
    late TestEnvironment env;
    setUp(() => env = TestEnvironment()); // 5 March 2026

    Future<void> add(
      String id,
      int amount, {
      MoneyCategory category = MoneyCategory.food,
      String date = '2026-03-04',
    }) => env.money.save(
      env.moneyEntry(id: id, amount: amount, category: category, date: date),
    );

    test('has no balance until the user enters one', () async {
      await add('a', 5000);
      expect((await env.money.read()).month(d('2026-03-05')).balance, isNull);
    });

    test('balance is the start plus received minus spent', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      await add('a', 30000);
      await add('b', 5000, category: MoneyCategory.refund);
      await add('c', 99999, date: '2026-02-28');
      await add('d', 99999, date: '2026-04-01');
      final month = (await env.money.read()).month(d('2026-03-31'));
      expect(month.balance, 75000);
      expect(month.totals.spent, 30000);
      expect(month.totals.received, 5000);
    });

    test('that is entered late does not count entries twice', () async {
      await add('a', 30000);
      await add('b', 10000, category: MoneyCategory.salary);
      await env.money.setCurrent(50000);
      final month = (await env.money.read()).month(d('2026-03-05'));
      expect(month.balance, 50000);
      expect(month.opening, 70000);
    });

    test('that is corrected gets an entry for the difference', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      await env.money.setCurrent(80000);
      await env.money.setCurrent(80000);
      var book = await env.money.read();
      expect(book.month(d('2026-03-05')).balance, 80000);
      expect(book.month(d('2026-03-05')).opening, 100000);
      expect(book.entries.single.category, MoneyCategory.otherSpent);
      expect(book.entries.single.note, DriftMoneyRepository.correctionNote);

      await env.money.setCurrent(90000);
      book = await env.money.read();
      expect(book.month(d('2026-03-05')).balance, 90000);
      expect(book.month(d('2026-03-05')).totals.received, 10000);
    });

    test('shows what left the account without an entry', () async {
      await env.money.setOpening(d('2026-02-01'), 100000);
      await add('a', 20000, date: '2026-02-10');
      var book = await env.money.read();
      expect(book.expectedOpening(d('2026-03-05')), 80000);
      expect(book.unrecorded(d('2026-02-01')), isNull);

      await env.money.setOpening(d('2026-03-01'), 65000);
      book = await env.money.read();
      expect(book.unrecorded(d('2026-02-01')), 15000);
    });

    test('says how much can be spent each day', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      await add('a', 10000);
      final month = (await env.money.read()).month(d('2026-03-05'));
      // 27 days are left, today included.
      expect(month.perDay(64000, d('2026-03-05')), 2000);
      expect(month.perDay(10000, d('2026-03-05')), isNull);
      expect(month.perDay(64000, d('2026-04-05')), isNull);
      // More than is in the account cannot be spent.
      expect(month.perDay(900000, d('2026-03-31')), 90000);
    });
  });

  test('the balance is low only below the limit', () {
    const settings = MoneySettings();
    expect(settings.isLow(9999), isTrue);
    expect(settings.isLow(10000), isFalse);
    expect(settings.isLow(-1), isTrue);
    expect(settings.copyWith(lowBalance: () => null).isLow(-1), isFalse);
  });

  test('settings are kept, and damaged ones become the defaults', () async {
    final env = TestEnvironment();
    expect((await env.settings.read()).money.lowBalance, 10000);
    await env.settings.setMoney(
      const MoneySettings(
        currency: Currency.eur,
        lowBalance: null,
        asksMonthly: false,
        monthlyLimit: 500000,
        categoryLimits: {MoneyCategory.food: 100000},
      ),
    );
    final money = (await env.settings.read()).money;
    expect(money.currency, Currency.eur);
    expect(money.lowBalance, isNull);
    expect(money.asksMonthly, isFalse);
    expect(money.monthlyLimit, 500000);
    expect(money.categoryLimits, {MoneyCategory.food: 100000});

    final odd = MoneySettings.fromJson(const {
      'currency': 'shells',
      'monthlyLimit': 'a lot',
      'categoryLimits': {'food': -5, 'yachts': 3},
    });
    expect(odd.currency, Currency.inr);
    expect(odd.monthlyLimit, isNull);
    expect(odd.categoryLimits, isEmpty);
  });

  group('the report', () {
    late TestEnvironment env;
    setUp(() async {
      env = TestEnvironment();
      final rows = [
        ('a', 10000, MoneyCategory.food, '2025-12-31'),
        ('b', 20000, MoneyCategory.travel, '2026-01-01'),
        ('c', 5000, MoneyCategory.food, '2026-03-01'),
        ('d', 15000, MoneyCategory.food, '2026-03-05'),
        ('e', 60000, MoneyCategory.bills, '2026-03-02'),
        ('f', 90000, MoneyCategory.salary, '2026-03-02'),
      ];
      for (final (id, amount, category, date) in rows) {
        await env.money.save(
          env.moneyEntry(
            id: id,
            amount: amount,
            category: category,
            date: date,
          ),
        );
      }
      await env.money.setOpening(d('2026-03-01'), 100000);
    });

    Future<MoneyReport> report(
      ReportRange range, [
      String day = '2026-03-01',
    ]) async => MoneyReport.of(
      await env.money.read(),
      range: range,
      day: d(day),
      today: d('2026-03-05'),
    );

    test('covers one month', () async {
      final march = await report(ReportRange.month);
      expect(march.title, 'March 2026');
      expect(march.totals.byCategory(income: false), [
        (category: MoneyCategory.bills, amount: 60000),
        (category: MoneyCategory.food, amount: 20000),
      ]);
      expect(march.totals.byCategory(income: true), [
        (category: MoneyCategory.salary, amount: 90000),
      ]);
      expect(march.opening, 100000);
      expect(march.closing, 110000);
      expect(march.isRunning, isTrue);
      expect(
        (await report(ReportRange.month, '2026-02-01')).isRunning,
        isFalse,
      );
    });

    test('covers one year', () async {
      final year = await report(ReportRange.year);
      expect(year.totals.spent, 100000);
      expect(year.byMonth(income: false), [
        (month: d('2026-01-01'), amount: 20000),
        (month: d('2026-02-01'), amount: 0),
        (month: d('2026-03-01'), amount: 80000),
      ]);
      expect(
        (await report(ReportRange.year, '2025-06-01')).totals.spent,
        10000,
      );
    });

    test('covers all time', () async {
      final all = await report(ReportRange.all);
      expect(all.totals.spent, 110000);
      expect(all.byMonth(income: false), hasLength(4));
      expect(
        all.totals
            .byCategory(income: false)
            .fold(0, (sum, part) => sum + part.amount),
        all.totals.spent,
      );
    });

    test('names what is missing between two balances', () async {
      expect((await report(ReportRange.month)).unrecorded, 0);
      expect((await report(ReportRange.all)).unrecorded, 0);
      await env.money.setOpening(d('2026-01-01'), 150000);
      final year = await report(ReportRange.year);
      // 1500 minus 200 in January is 1300, but March began with 1000.
      expect(year.unrecorded, 30000);
      expect(
        year.opening! +
            year.totals.received -
            year.totals.spent -
            year.unrecorded,
        year.closing,
      );
    });

    test('works without any entries', () async {
      final empty = MoneyReport.of(
        await TestEnvironment().money.read(),
        range: ReportRange.all,
        day: d('2026-03-01'),
        today: d('2026-03-05'),
      );
      expect(empty.totals.spent, 0);
      expect(empty.byMonth(income: false), hasLength(1));
    });

    test('does not hide small shares', () {
      expect(formatShare(1, 1000), '<1%');
      expect(formatShare(1, 3), '33%');
      expect(formatShare(5, 5), '100%');
    });
  });

  test('the spreadsheet file is safe to open', () async {
    final env = TestEnvironment();
    await env.money.save(
      env.moneyEntry(amount: 9950, note: '=HYPERLINK("http://x")'),
    );
    await env.money.save(
      env.moneyEntry(
        id: 'x2',
        category: MoneyCategory.prize,
        date: '2026-03-05',
        note: 'First, "gold"\nmedal',
      ),
    );
    final month = (await env.money.read()).month(d('2026-03-05'));
    expect(
      moneyCsv(month.totals),
      'Date,Type,Category,What for,Amount\r\n'
      '2026-03-04,Spent,Food and drinks,"\'=HYPERLINK(""http://x"")",99.50\r\n'
      '2026-03-05,Received,Prize money,"First, ""gold""\nmedal",250\r\n',
    );
  });

  group('the question on the 1st', () {
    late TestEnvironment env;
    setUp(() => env = TestEnvironment());

    Iterable<DateTime> questions() => [
      for (final request in env.gateway.scheduled.values)
        if (request.payload == Routes.money) request.fireAt,
    ];

    test('is not asked of people who do not use Money', () async {
      await env.scheduler.sync();
      expect(questions(), isEmpty);
    });

    test('arrives at nine in the months to come', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      await env.scheduler.sync();
      expect(questions(), hasLength(6));
      expect(questions().first, DateTime(2026, 4, 1, 9));
      expect(questions().last, DateTime(2026, 9, 1, 9));
    });

    test('is not repeated once it was answered', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      env.now = DateTime(2026, 4, 1, 7);
      await env.scheduler.sync();
      expect(questions().first, DateTime(2026, 4, 1, 9));
      await env.money.setCurrent(40000);
      await env.scheduler.sync();
      expect(questions().first, DateTime(2026, 5, 1, 9));
    });

    test('can be turned off', () async {
      await env.money.setOpening(d('2026-03-01'), 100000);
      await env.scheduler.sync();
      await env.settings.setMoney(const MoneySettings(asksMonthly: false));
      await env.scheduler.sync();
      expect(questions(), isEmpty);
    });

    test('never contains an amount', () async {
      await env.money.setOpening(d('2026-03-01'), 123400);
      await env.scheduler.sync();
      for (final request in env.gateway.scheduled.values) {
        expect('${request.title} ${request.body}', isNot(contains('1,234')));
      }
      await env.settings.setHideNotificationDetails(hide: true);
      await env.scheduler.sync();
      expect(env.gateway.scheduled.values.first.title, 'Reminder');
    });
  });

  group('backups', () {
    test('bring the money back', () async {
      final env = TestEnvironment();
      await fill(env);
      await env.settings.setMoney(const MoneySettings(monthlyLimit: 700000));
      final text = (await BackupData.read(env.db, now: env.now)).encode('Nex');

      final other = TestEnvironment();
      await BackupData.parse(text)
          .restoreInto(other.db, verifySettings: other.settings.read);
      final month = (await other.money.read()).month(d('2026-03-05'));
      expect(month.balance, 475000);
      expect(month.totals.entries.single.note, 'Lunch');
      expect((await other.settings.read()).money.monthlyLimit, 700000);
    });

    test('from before the Money section can be restored', () async {
      final env = TestEnvironment();
      await fill(env);
      final json = jsonDecode(
        (await BackupData.read(env.db, now: env.now)).encode('Nex'),
      ) as Map<String, dynamic>;
      json
        ..remove('moneyEntries')
        ..remove('monthlyBalances');
      expect(
        () => BackupData.parse(jsonEncode(json)),
        throwsA(anything),
        reason: 'in a new backup, a missing table is damage',
      );
      json['schemaVersion'] = 4;
      final old = BackupData.parse(jsonEncode(json));
      final other = TestEnvironment();
      await old.restoreInto(other.db, verifySettings: other.settings.read);
      expect((await other.money.read()).isEmpty, isTrue);
      expect(await other.opportunities.find('o1'), isNotNull);
    });
  });
}
