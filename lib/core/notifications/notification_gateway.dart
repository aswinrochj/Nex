import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the user currently allows.
typedef NotificationAccess = ({bool notifications, bool exactAlarms});

@immutable
class NotificationRequest {
  const NotificationRequest({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    required this.fireAt,
    required this.exact,
  });

  final int id;
  final String title;
  final String body;
  final String payload;

  /// Wall-clock time in the device's current time zone.
  final DateTime fireAt;
  final bool exact;
}

/// The only door to the platform's notification system. Tests replace it.
abstract interface class NotificationGateway {
  /// Must complete before anything else is called. [onOpen] receives the
  /// payload of a tapped notification.
  Future<void> initialize({void Function(String? payload)? onOpen});

  /// The payload of the notification that started the app, if one did.
  Future<String?> launchPayload();

  /// Reads the device's time zone again and returns its name.
  Future<String> refreshTimeZone();

  /// Converts a wall-clock time to an instant in that time zone.
  DateTime toInstant(DateTime wallClock);

  Future<NotificationAccess> access();
  Future<void> requestNotifications();
  Future<void> requestExactAlarms();

  Future<void> schedule(NotificationRequest request);
  Future<void> cancel(int id);
  Future<Set<int>> pendingIds();
  Future<void> showTest();

  /// Sends a test through the alarm system in one minute, like a reminder.
  Future<void> scheduleTest();
}

/// Overridden in `main`.
final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => throw StateError('notificationGatewayProvider must be overridden'),
);
