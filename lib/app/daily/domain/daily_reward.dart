import '/app/ride/domain/ride_event.dart';

/// The 7-day reward: the first visit of a day gives a bonus for the next game. Days in a row climb to
/// day 7, a missed day starts again at day 1. Day 7 also gives the gold livery (garage, version 1.2).
abstract final class DailyReward {
  static const List<List<GiftKind>> days = [
    [GiftKind.shield],
    [GiftKind.magnet],
    [GiftKind.car],
    [GiftKind.shield],
    [GiftKind.rocket],
    [GiftKind.magnet],
    [GiftKind.shield, GiftKind.rocket],
  ];

  static const int liveryDay = 7;

  /// The day to claim on [today] after the last claim of day [lastDay] on [lastClaim] (day numbers since
  /// the epoch), or null when today is already claimed.
  static int? due({required int today, required int? lastClaim, required int lastDay}) {
    if (lastClaim == today) {
      return null;
    }
    return lastClaim == today - 1 ? lastDay % days.length + 1 : 1;
  }
}
