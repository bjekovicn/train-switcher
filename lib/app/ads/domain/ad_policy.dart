/// How often ads may come. Only ad timing: never difficulty, points, time or the sign of a ride.
class AdPolicy {
  const AdPolicy({
    required this.interFirstAfterRides,
    required this.interEveryRides,
    required this.interMinGap,
    required this.interAfterReward,
    required this.shieldAdsPerDay,
    required this.continueOffer,
  });

  /// No full-screen ad in the first this many games on a phone.
  final int interFirstAfterRides;

  /// At most one full-screen ad every this many games.
  final int interEveryRides;

  /// At least this long between two full-screen ads, and after a rewarded one.
  final Duration interMinGap;
  final Duration interAfterReward;

  /// "Start with a shield" rewarded ads per day.
  final int shieldAdsPerDay;

  /// How long "Continue with 1 life" stays on screen.
  final Duration continueOffer;
}
