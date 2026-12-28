import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/constants/layout.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/utilities/clock.dart';
import '../../../core/utilities/formats.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/page_body.dart';
import '../../../core/widgets/section_header.dart';
import '../../agenda/data/agenda_repository.dart';
import '../../agenda/domain/agenda_item.dart';
import '../../agenda/ui/agenda_tile.dart';
import '../domain/calendar_view.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  var _mode = CalendarMode.month;
  late var _focus = ref.read(todayProvider);
  final _shown = {...AgendaKind.values};

  void _move(int steps) => setState(() => _focus = _mode.move(_focus, steps));

  String get _title => switch (_mode) {
    CalendarMode.month => DateFormat('MMMM y').format(_focus.at()),
    CalendarMode.week =>
      '${DateFormat('d MMM').format(_focus.startOfWeek.at())} – '
          '${formatDate(_focus.startOfWeek.addDays(6))}',
    CalendarMode.day => DateFormat('EEE, d MMM y').format(_focus.at()),
  };

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final range = _mode.range(_focus);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _focus = today),
            child: const Text('Today'),
          ),
          const SizedBox(width: Insets.sm),
        ],
      ),
      body: PageBody(
        // Leaves 48 px for each day of the week on common phones.
        margin: Insets.sm,
        children: [
          SegmentedButton<CalendarMode>(
            showSelectedIcon: false,
            segments: [
              for (final mode in CalendarMode.values)
                ButtonSegment(value: mode, label: Text(mode.label)),
            ],
            selected: {_mode},
            onSelectionChanged: (modes) => setState(() => _mode = modes.single),
          ),
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous ${_mode.name}',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _move(-1),
              ),
              Expanded(
                child: Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next ${_mode.name}',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _move(1),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: Insets.sm,
              children: [
                for (final kind in AgendaKind.values)
                  FilterChip(
                    showCheckmark: false,
                    avatar: _Dot(kind, size: 10),
                    label: Text(kind.label),
                    selected: _shown.contains(kind),
                    onSelected: (on) => setState(
                      () => on ? _shown.add(kind) : _shown.remove(kind),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Insets.sm),
          AsyncValueView(
            value: ref.watch(agendaProvider(range)),
            onRetry: () => ref.invalidate(agendaProvider(range)),
            builder: (items) {
              final byDate = <LocalDate, List<AgendaItem>>{};
              for (final item in items) {
                if (_shown.contains(item.kind)) {
                  byDate.putIfAbsent(item.date, () => []).add(item);
                }
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_mode == CalendarMode.month)
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity.abs() > 200) _move(velocity > 0 ? -1 : 1);
                      },
                      child: _MonthGrid(
                        range: range,
                        focus: _focus,
                        today: today,
                        byDate: byDate,
                        onSelect: (date) => setState(() => _focus = date),
                      ),
                    ),
                  if (_mode == CalendarMode.week)
                    for (var day = 0; day < 7; day++)
                      _Day(
                        range.from.addDays(day),
                        byDate[range.from.addDays(day)],
                      )
                  else
                    _Day(_focus, byDate[_focus]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.date, this.items);

  final LocalDate date;
  final List<AgendaItem>? items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(formatLongDate(date)),
        if (items == null)
          Text(
            'Nothing planned',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else
          AgendaCard(items!),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.range,
    required this.focus,
    required this.today,
    required this.byDate,
    required this.onSelect,
  });

  final DateRange range;
  final LocalDate focus;
  final LocalDate today;
  final Map<LocalDate, List<AgendaItem>> byDate;
  final ValueChanged<LocalDate> onSelect;

  @override
  Widget build(BuildContext context) {
    final weeks = (range.from.daysUntil(range.to) + 1) ~/ 7;
    final labels = Theme.of(context).textTheme.labelSmall;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Insets.sm),
        child: Column(
          children: [
            Row(
              children: [
                for (final name in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: labels,
                      ),
                    ),
                  ),
              ],
            ),
            for (var week = 0; week < weeks; week++)
              Row(
                children: [
                  for (var day = 0; day < 7; day++)
                    Expanded(child: _cell(range.from.addDays(week * 7 + day))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(LocalDate date) => _DayCell(
    date: date,
    items: byDate[date] ?? const [],
    isSelected: date == focus,
    isToday: date == today,
    isOutside: date.month != focus.month,
    onTap: () => onSelect(date),
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.items,
    required this.isSelected,
    required this.isToday,
    required this.isOutside,
    required this.onTap,
  });

  final LocalDate date;
  final List<AgendaItem> items;
  final bool isSelected;
  final bool isToday;
  final bool isOutside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final kinds = {for (final item in items) item.kind};

    return Semantics(
      button: true,
      selected: isSelected,
      label: [
        formatLongDate(date),
        if (isToday) 'today',
        items.isEmpty ? 'nothing planned' : plural(items.length, 'item'),
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 3,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? scheme.primary : null,
                  border: isToday && !isSelected
                      ? Border.all(color: scheme.primary)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  // The cell has a fixed size, so its number must too.
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? scheme.onPrimary
                        : isOutside
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                    fontWeight: isToday ? FontWeight.w700 : null,
                  ),
                ),
              ),
              SizedBox(
                height: 6,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    for (final kind in AgendaKind.values)
                      if (kinds.contains(kind)) _Dot(kind, size: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.kind, {required this.size});

  final AgendaKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: kind.color(Theme.of(context).brightness),
      ),
    );
  }
}
