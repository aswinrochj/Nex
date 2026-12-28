import 'package:intl/intl.dart';

import '../domain/local_date.dart';

String formatDate(LocalDate date) => DateFormat('d MMM y').format(date.at());

String formatLongDate(LocalDate date) =>
    DateFormat('EEEE, d MMMM y').format(date.at());

String formatTime(LocalTime time) =>
    DateFormat.jm().format(LocalDate(2000, 1, 1).at(time));

String formatDateTime(LocalDate date, LocalTime? time) => time == null
    ? formatDate(date)
    : '${formatDate(date)}, ${formatTime(time)}';

String formatTimestamp(DateTime instant) =>
    DateFormat('d MMM y, h:mm a').format(instant.toLocal());

/// "Today", "Tomorrow", "In 5 days", "3 days ago", or the date itself when it
/// is more than a month away.
String formatRelative(LocalDate date, LocalDate today) =>
    switch (today.daysUntil(date)) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      > 1 && <= 30 && final days => 'In $days days',
      < -1 && >= -30 && final days => '${-days} days ago',
      _ => formatDate(date),
    };

String formatBytes(int bytes) => switch (bytes) {
  < 1024 => '$bytes B',
  < 1024 * 1024 => '${(bytes / 1024).toStringAsFixed(0)} KB',
  _ => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB',
};

String plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';
