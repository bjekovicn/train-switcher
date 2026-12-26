/// How often ads and reminders may come. Only ad timing: never difficulty, points, time or the sign of a ride.
class AdPolicyEntity {
  const AdPolicyEntity({
    required this.interFirstAfterRides,
    required this.interEveryRides,
    required this.interMinGap,
    required this.interAfterReward,
    required this.stashAdsPerDay,
    required this.continueOffer,
    required this.endGiftAdsPerDay,
    required this.interSkipAfterRewards,
    required this.bannersOn,
    required this.reminderFirstAfterDays,
    required this.reminderCount,
  });

  /// No full-screen ad in the first this many games on a phone.
  final int interFirstAfterRides;

  /// At most one full-screen ad every this many games.
  final int interEveryRides;

  /// At least this long between two full-screen ads, and after a rewarded one.
  final Duration interMinGap;
  final Duration interAfterReward;

  /// "Free power-up for your stash" rewarded ads per day.
  final int stashAdsPerDay;

  /// How long "Continue with 1 life" stays on screen.
  final Duration continueOffer;

  /// "Gift for your stash" rewarded ads on the end screen per day; 0 hides the offer.
  final int endGiftAdsPerDay;

  /// No full-screen ad for the rest of the day after this many rewarded ads today; 0 is off.
  final int interSkipAfterRewards;

  /// Banners on home and the end screen.
  final bool bannersOn;

  /// The first reminder after this many days away; the next ones wait longer ([reminderDays]).
  final int reminderFirstAfterDays;

  /// At most this many reminders while the player stays away; 0 is off.
  final int reminderCount;

  /// Days after the last visit on which a reminder comes: d, 2d + 1, 4d + 2 (3, 7, 14), the first [reminderCount].
  List<int> get reminderDays {
    final int d = reminderFirstAfterDays;
    return [d, 2 * d + 1, 4 * d + 2].take(reminderCount).toList();
  }
}
