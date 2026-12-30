import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/domain/local_date.dart';
import '../../money/domain/money_settings.dart';
import '../../reminders/domain/reminder_defaults.dart';
import '../../reminders/domain/reminder_spec.dart';

class AppSettings {
  const AppSettings({
    this.userName,
    this.themeMode = ThemeMode.light,
    this.hideNotificationDetails = false,
    this.reminderDefaults = const {},
    this.money = const MoneySettings(),
    this.moneyAskedIn,
  });

  /// Shown in the greeting. Null if the user has not given one.
  final String? userName;
  final ThemeMode themeMode;

  /// Show only "You have a reminder" on the lock screen and in the shade.
  final bool hideNotificationDetails;

  /// Only the groups the user has changed.
  final Map<ReminderGroup, List<ReminderSpec>> reminderDefaults;

  final MoneySettings money;

  /// The last month in which the app asked for the bank balance by itself.
  final LocalDate? moneyAskedIn;

  List<ReminderSpec> remindersFor(ReminderGroup group) =>
      reminderDefaults[group] ?? group.initial;
}

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();
  Future<AppSettings> read();

  /// An empty name removes it.
  Future<void> setUserName(String name);
  Future<void> setThemeMode(ThemeMode mode);
  Future<void> setHideNotificationDetails({required bool hide});
  Future<void> setReminderDefaults(
    ReminderGroup group,
    List<ReminderSpec> specs,
  );
  Future<void> setMoney(MoneySettings settings);
  Future<void> setMoneyAskedIn(LocalDate month);
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  static const _userName = 'userName';
  static const _theme = 'themeMode';
  static const _hideDetails = 'hideNotificationDetails';
  static const _money = 'money';
  static const _moneyAskedIn = 'moneyAskedIn';
  static String _reminders(ReminderGroup group) => 'reminders.${group.name}';

  @override
  Stream<AppSettings> watch() => _db.select(_db.settings).watch().map(_parse);

  @override
  Future<AppSettings> read() async =>
      _parse(await _db.select(_db.settings).get());

  static AppSettings _parse(List<Setting> rows) {
    final values = {for (final row in rows) row.key: jsonDecode(row.value)};
    return AppSettings(
      userName: switch (values[_userName]) {
        final String name when name.isNotEmpty => name,
        _ => null,
      },
      themeMode:
          ThemeMode.values.asNameMap()[values[_theme]] ?? ThemeMode.light,
      hideNotificationDetails: values[_hideDetails] == true,
      reminderDefaults: {
        for (final group in ReminderGroup.values)
          if (values[_reminders(group)] case final List<dynamic> list)
            group: [
              for (final item in list)
                ReminderSpec.fromJson(item as Map<String, dynamic>),
            ],
      },
      money: MoneySettings.fromJson(values[_money]),
      moneyAskedIn: switch (values[_moneyAskedIn]) {
        final String month => LocalDate.parse(month),
        _ => null,
      },
    );
  }

  Future<void> _write(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(Setting(key: key, value: jsonEncode(value)));

  @override
  Future<void> setUserName(String name) => _write(_userName, name.trim());

  @override
  Future<void> setThemeMode(ThemeMode mode) => _write(_theme, mode.name);

  @override
  Future<void> setHideNotificationDetails({required bool hide}) =>
      _write(_hideDetails, hide);

  @override
  Future<void> setReminderDefaults(
    ReminderGroup group,
    List<ReminderSpec> specs,
  ) => _write(_reminders(group), [for (final spec in specs) spec.toJson()]);

  @override
  Future<void> setMoney(MoneySettings settings) =>
      _write(_money, settings.toJson());

  @override
  Future<void> setMoneyAskedIn(LocalDate month) =>
      _write(_moneyAskedIn, '$month');
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
);

/// Loaded before the first frame, so the app never flashes the wrong theme.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final updates = ref
        .watch(settingsRepositoryProvider)
        .watch()
        .listen((settings) => state = settings);
    ref.onDispose(updates.cancel);
    return ref.watch(initialSettingsProvider);
  }
}
