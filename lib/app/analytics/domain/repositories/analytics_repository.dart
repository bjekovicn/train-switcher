import '/app/analytics/domain/entities/analytics_event.dart';

/// Firebase Analytics (Android). Never waits and never fails: without Firebase nothing is sent.
abstract interface class AnalyticsRepository {
  void log(AnalyticsEvent event);

  /// The rides finished on this phone, as a bucket (1-5, 6-20, 21-100, 100+).
  void setRides(int games);

  /// The streak of days, as a bucket (0, 1-2, 3-6, 7+).
  void setStreak(int days);
}
