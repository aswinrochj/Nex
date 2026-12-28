import 'package:drift/drift.dart';

import '../domain/local_date.dart';

class LocalDateConverter extends TypeConverter<LocalDate, String> {
  const LocalDateConverter();
  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);
  @override
  String toSql(LocalDate value) => value.toString();
}

class LocalTimeConverter extends TypeConverter<LocalTime, String> {
  const LocalTimeConverter();
  @override
  LocalTime fromSql(String fromDb) => LocalTime.parse(fromDb);
  @override
  String toSql(LocalTime value) => value.toString();
}

/// Stores a moment in time as UTC milliseconds.
class InstantConverter extends TypeConverter<DateTime, int> {
  const InstantConverter();
  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);
  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}
