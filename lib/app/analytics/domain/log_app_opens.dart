import 'dart:async';

import 'package:injectable/injectable.dart';

import '/app/analytics/domain/entities/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';

/// Logs where the app was opened from: `app_open_source` (the reminder or not).
@lazySingleton
class LogAppOpens {
  LogAppOpens(this._reminder, this._analytics);

  final ReminderRepository _reminder;
  final AnalyticsRepository _analytics;
  StreamSubscription<bool>? _subscription;

  /// Starts listening (before [ReminderRepository.checkLaunch]); a second call does nothing.
  void start() => _subscription ??= _reminder.opens.listen(
    (reminder) => _analytics.log(AnalyticsEvent.appOpenSource(reminder: reminder)),
  );
}
