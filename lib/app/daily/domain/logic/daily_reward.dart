import '/app/ride/domain/entities/gift_kind.dart';

/// The 7-day reward: the first visit of a day puts items into the stash. Days in a row climb to day 7 (a chest with
/// more items, stars and the gold locomotive); a missed day starts again at day 1, unless the player saves the streak
/// with a rewarded ad (one missed day, at most once a week). No rocket: it scores too much for a fair leaderboard.
abstract final class DailyReward {
  static const List<List<GiftKind>> days = [
    [GiftKind.shield],
    [GiftKind.magnet],
    [GiftKind.car],
    [GiftKind.shield],
    [GiftKind.magnet],
    [GiftKind.car],
    [GiftKind.shield, GiftKind.magnet],
  ];

  /// Day 7: the chest, its stars, and the gold locomotive.
  static const int chestDay = 7;
  static const int chestStars = 5;

  /// A saved streak needs this many days since the last save.
  static const int saveEvery = 7;

  /// The day to claim on [today] after the last claim of day [lastDay] on [lastClaim] (day numbers since
  /// the epoch), or null when today is already claimed.
  static int? due({required int today, required int? lastClaim, required int lastDay}) {
    if (lastClaim == today) {
      return null;
    }
    return lastClaim == today - 1 ? lastDay % days.length + 1 : 1;
  }

  /// The day a rewarded ad would keep: exactly one day was missed and no streak was saved in the last
  /// [saveEvery] days. Null otherwise.
  static int? saveable({required int today, required int? lastClaim, required int lastDay, required int? savedOn}) {
    if (lastClaim != today - 2 || lastDay == 0 || (savedOn != null && today - savedOn < saveEvery)) {
      return null;
    }
    return lastDay % days.length + 1;
  }
}
