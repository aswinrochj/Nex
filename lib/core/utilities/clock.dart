import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/local_date.dart';

/// Source of the current time. Override in tests to pin the clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current local time as the UI should see it. It refreshes whenever the
/// app returns to the foreground, so "today" is right after a night in the
/// background.
final currentTimeProvider = NotifierProvider<CurrentTime, DateTime>(
  CurrentTime.new,
);

final todayProvider = Provider<LocalDate>(
  (ref) => LocalDate.of(ref.watch(currentTimeProvider)),
);

class CurrentTime extends Notifier<DateTime> {
  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    final listener = AppLifecycleListener(onResume: () => state = clock());
    ref.onDispose(listener.dispose);
    return clock();
  }
}
