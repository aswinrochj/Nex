import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'notification_gateway.dart';

class AndroidNotificationGateway implements NotificationGateway {
  final _plugin = FlutterLocalNotificationsPlugin();
  tz.Location _zone = tz.UTC;

  static const _testId = 0;
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Deadlines, interviews, events and birthdays',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      // On a locked screen Android shows only that there is a notification,
      // if the user has chosen to hide sensitive content.
      visibility: NotificationVisibility.private,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  @override
  Future<void> initialize({void Function(String? payload)? onOpen}) async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) =>
          onOpen?.call(response.payload),
    );
    await refreshTimeZone();
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false
        ? details?.notificationResponse?.payload
        : null;
  }

  @override
  Future<String> refreshTimeZone() async {
    final name = (await FlutterTimezone.getLocalTimezone()).identifier;
    try {
      _zone = tz.getLocation(name);
    } on tz.LocationNotFoundException {
      // A zone newer than the bundled data. toInstant falls back to Dart's
      // own conversion.
      _zone = tz.UTC;
    }
    return name;
  }

  @override
  DateTime toInstant(DateTime t) => _zone == tz.UTC
      ? t.toUtc()
      : tz.TZDateTime(_zone, t.year, t.month, t.day, t.hour, t.minute).toUtc();

  @override
  Future<NotificationAccess> access() async => (
    notifications: await _android.areNotificationsEnabled() ?? false,
    exactAlarms: await _android.canScheduleExactNotifications() ?? false,
  );

  @override
  Future<void> requestNotifications() async {
    final granted = await _android.requestNotificationsPermission();
    // After two refusals Android stops asking, so offer the settings page.
    if (granted != true) await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> requestExactAlarms() => _android.requestExactAlarmsPermission();

  @override
  Future<void> schedule(NotificationRequest request) => _plugin.zonedSchedule(
    id: request.id,
    title: request.title,
    body: request.body,
    payload: request.payload,
    scheduledDate: tz.TZDateTime.from(toInstant(request.fireAt), _zone),
    notificationDetails: _details,
    androidScheduleMode: request.exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<Set<int>> pendingIds() async => {
    for (final request in await _plugin.pendingNotificationRequests())
      // The test belongs to no record, so the scheduler must not cancel it.
      if (request.id != _testId) request.id,
  };

  @override
  Future<void> scheduleTest() async => _plugin.zonedSchedule(
    id: _testId,
    title: 'Test reminder',
    body: 'Reminders arrive when the app is closed.',
    scheduledDate: tz.TZDateTime.now(_zone).add(const Duration(minutes: 1)),
    notificationDetails: _details,
    androidScheduleMode: (await access()).exactAlarms
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> showTest() => _plugin.show(
    id: _testId,
    title: 'Test notification',
    body: 'Notifications are working.',
    notificationDetails: _details,
  );
}
