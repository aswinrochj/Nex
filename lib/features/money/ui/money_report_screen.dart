import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/app_info.dart';
import '../../../app/constants/layout.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/form_scaffold.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../settings/data/settings_repository.dart';
import '../data/money_repository.dart';
import '../domain/money_amount.dart';
import '../domain/money_book.dart';
import '../domain/money_report.dart';
import 'category_pie.dart';
import 'period_bar.dart';

/// Opens Android's share sheet with one file.
typedef ReportSharer = Future<void> Function(
  String fileName,
  String mimeType,
  List<int> bytes,
);

final reportSharerProvider = Provider<ReportSharer>(
  (ref) => (fileName, mimeType, bytes) async {
    final file = File(p.join((await getTemporaryDirectory()).path, fileName));
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
  },
);

enum _ShareAs { picture, spreadsheet }

/// Where the money went, as a pie chart, for a month, a year or all time.
class MoneyReportScreen extends ConsumerStatefulWidget {
  const MoneyReportScreen({super.key});

  @override
  ConsumerState<MoneyReportScreen> createState() => _MoneyReportScreenState();
}

class _MoneyReportScreenState extends ConsumerState<MoneyReportScreen> {
  final _picture = GlobalKey();

  /// The month, or a month of the year, to show. Null for the current one.
  LocalDate? _picked;
  var _range = ReportRange.month;
  var _income = false;
  var _busy = false;

  Future<void> _share(_ShareAs kind, MoneyReport report) async {
    setState(() => _busy = true);
    final name = 'money-${report.title.toLowerCase().replaceAll(' ', '-')}';
    try {
      final share = ref.read(reportSharerProvider);
      switch (kind) {
        case _ShareAs.picture:
          final boundary =
              _picture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await share('$name.png', 'image/png', bytes!.buffer.asUint8List());
        case _ShareAs.spreadsheet:
          // The mark at the start tells spreadsheet apps that it is UTF-8.
          await share(
            '$name.csv',
            'text/csv',
            utf8.encode('\uFEFF${moneyCsv(report.totals)}'),
          );
      }
    } on Object {
      if (mounted) showMessage(context, 'The report could not be shared.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = ref.watch(moneyBookProvider);
    final report = book.value == null ? null : _reportOf(book.value!);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Money report'),
        actions: [
          PopupMenuButton<_ShareAs>(
            tooltip: 'Share report',
            icon: const Icon(Icons.share_outlined),
            enabled:
                !_busy && report != null && report.totals.entries.isNotEmpty,
            onSelected: (kind) => _share(kind, report!),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _ShareAs.picture,
                child: Text('Share as picture'),
              ),
              PopupMenuItem(
                value: _ShareAs.spreadsheet,
                child: Text('Share as spreadsheet (CSV)'),
              ),
            ],
          ),
          const SizedBox(width: Insets.xs),
        ],
      ),
      body: AsyncValueView(
        value: book,
        onRetry: () => ref.invalidate(moneyBookProvider),
        builder: (book) => _content(book, report!),
      ),
    );
  }

  MoneyReport _reportOf(MoneyBook book) => MoneyReport.of(
    book,
    range: _range,
    day: _picked ?? ref.watch(todayProvider),
    today: ref.watch(todayProvider),
  );

  Widget _content(MoneyBook book, MoneyReport report) {
    final today = ref.watch(todayProvider);
    final day = _picked ?? today.firstOfMonth;
    final isLast = _range == ReportRange.month
        ? day == today.firstOfMonth
        : day.year == today.year;
    void move(int by) => setState(() {
      final next = _range == ReportRange.month
          ? day.addMonths(by)
          : LocalDate(day.year + by, day.month, 1);
      // Later months of this year have not come yet.
      _picked = next >= today.firstOfMonth ? null : next;
    });

    // The picture brings the other half of the usual margin with it.
    const inset = EdgeInsets.symmetric(horizontal: Insets.sm);
    return PageBody(
      margin: Insets.sm,
      children: [
        Padding(
          padding: inset,
          child: SegmentedButton<ReportRange>(
            showSelectedIcon: false,
            segments: [
              for (final range in ReportRange.values)
                ButtonSegment(value: range, label: Text(range.label)),
            ],
            selected: {_range},
            onSelectionChanged: (selection) =>
                setState(() => _range = selection.single),
          ),
        ),
        const SizedBox(height: Insets.sm),
        if (_range != ReportRange.all)
          PeriodBar(
            title: report.title,
            unit: _range == ReportRange.month ? 'month' : 'year',
            onPrevious: () => move(-1),
            onNext: isLast ? null : () => move(1),
          ),
        Padding(
          padding: inset,
          child: Wrap(
            spacing: Insets.sm,
            children: [
              for (final income in [false, true])
                ChoiceChip(
                  label: Text(income ? 'Received' : 'Spent'),
                  selected: _income == income,
                  onSelected: (_) => setState(() => _income = income),
                ),
            ],
          ),
        ),
        const SizedBox(height: Insets.sm),
        RepaintBoundary(
          key: _picture,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(Insets.sm),
              child: _Report(book: book, report: report, income: _income),
            ),
          ),
        ),
      ],
    );
  }
}

class _Report extends ConsumerWidget {
  const _Report({
    required this.book,
    required this.report,
    required this.income,
  });

  final MoneyBook book;
  final MoneyReport report;
  final bool income;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currency = ref.watch(settingsProvider).money.currency;
    final MoneyTotals(:received, :spent) = report.totals;
    final total = report.totals.total(income: income);
    final months = report.byMonth(income: income);
    final word = income ? 'received' : 'spent';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${ref.watch(appInfoProvider).name} · ${report.title}',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: Insets.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Column(
              spacing: Insets.sm,
              children: [
                if (report.opening case final opening?)
                  _Row('Balance at the start', currency.format(opening)),
                _Row('Received', currency.format(received)),
                _Row('Spent', currency.format(spent)),
                _Row(
                  received >= spent
                      ? 'Received more than spent'
                      : 'Spent more than received',
                  currency.format((received - spent).abs()),
                ),
                if (report.unrecorded != 0)
                  _Row(
                    report.unrecorded > 0
                        ? 'Left without an entry'
                        : 'Arrived without an entry',
                    currency.format(report.unrecorded.abs()),
                  ),
                if (report.closing case final closing?)
                  _Row(
                    report.isRunning ? 'Balance now' : 'Balance at the end',
                    currency.format(closing),
                  ),
              ],
            ),
          ),
        ),
        SectionHeader(income ? 'Where it came from' : 'Where it went'),
        Card(
          child: total == 0
              ? EmptyState(
                  icon: Icons.pie_chart_outline,
                  title: 'Nothing $word',
                  message: 'There are no entries in this period.',
                )
              : Padding(
                  padding: const EdgeInsets.all(Insets.md),
                  child: CategoryPie(
                    parts: report.totals.byCategory(income: income),
                    total: total,
                    format: currency.format,
                  ),
                ),
        ),
        if (total > 0 && months.length > 1) ...[
          SectionHeader(income ? 'Received by month' : 'Spent by month'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: _MonthBars(months, currency: currency),
            ),
          ),
        ] else if (total > 0) ...[
          if (_comparison(currency) case final text?)
            Padding(
              padding: const EdgeInsets.only(top: Insets.md),
              child: Text(text),
            ),
          SectionHeader(income ? 'Largest amounts' : 'Biggest spending'),
          Card(child: _Largest(report.totals, income: income)),
        ],
      ],
    );
  }

  /// How this month compares with the one before, if that has entries.
  String? _comparison(Currency currency) {
    final month = report.byMonth(income: income).single;
    final before = month.month.addMonths(-1);
    final then = book.month(before).totals.total(income: income);
    if (then == 0) return null;
    final change = month.amount - then;
    final name = DateFormat('MMMM').format(before.at());
    return change == 0
        ? 'The same as in $name.'
        : '${currency.format(change.abs())} ${change > 0 ? 'more' : 'less'} '
              'than in $name.';
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: Insets.sm,
      children: [
        Expanded(child: Text(label)),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    ),
  );
}

class _MonthBars extends StatelessWidget {
  const _MonthBars(this.months, {required this.currency});

  final List<MonthTotal> months;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final most = months.map((m) => m.amount).reduce(math.max);
    return Column(
      spacing: Insets.sm,
      children: [
        for (final (:month, :amount) in months)
          MergeSemantics(
            child: Row(
              spacing: Insets.sm,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(DateFormat('MMM y').format(month.at())),
                ),
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: most == 0 ? 0 : amount / most,
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    currency.format(amount),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Largest extends ConsumerWidget {
  const _Largest(this.totals, {required this.income});

  final MoneyTotals totals;
  final bool income;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(settingsProvider).money.currency;
    final entries =
        totals.entries.where((e) => e.category.isIncome == income).toList()
          ..sort((a, b) => b.amount.compareTo(a.amount));
    return Column(
      children: [
        for (final (index, entry) in entries.take(3).indexed) ...[
          if (index > 0) const Divider(),
          ListTile(
            leading: Icon(entry.category.icon),
            title: Text(entry.note ?? entry.category.label),
            subtitle: Text(DateFormat('d MMM y').format(entry.date.at())),
            trailing: Text(
              currency.format(entry.amount),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ],
    );
  }
}
