/// How often ads and reminders may come (Nick, 3.12., reminders 8.12.). Rewarded ads come only when the player picks one.
///
/// These are the defaults: Remote Config may change them within fixed ranges (Nick, 7.12.), see
/// `AdPolicyRemoteConfigService`.
class AppBehaviorConfig {
  const AppBehaviorConfig._();

  /// No full-screen ad in the first this many games on a phone.
  static const int gamesBeforeAd = 5;

  /// At most one full-screen ad every this many games.
  static const int gamesBetweenAds = 3;

  /// At least this long between two full-screen ads.
  static const Duration adGap = Duration(minutes: 3);

  /// No full-screen ad this soon after a rewarded one.
  static const Duration adAfterRewarded = Duration(minutes: 1);

  /// "Free power-up for your stash" rewarded ads per day.
  static const int stashAdsPerDay = 3;

  /// How long "Continue with 1 life" stays on screen.
  static const Duration continueOffer = Duration(seconds: 5);

  /// "Gift for your stash" rewarded ads on the end screen per day (Nick, 8.12.).
  static const int endGiftAdsPerDay = 2;

  /// No full-screen ad for the rest of the day once the player has watched this many rewarded ads today; 0 is off
  /// (a lever for A/B tests).
  static const int interSkipAfterRewards = 0;

  /// The first reminder comes after this many days without opening the game (Nick, 8.12.). The next ones wait
  /// longer: 2 × days + 1, then 4 × days + 2 (3, 7 and 14 days by default). Then nothing until the player is back.
  static const int reminderFirstAfterDays = 3;

  /// At most this many reminders while the player stays away; 0 turns them off.
  static const int reminderCount = 3;

  /// A banner at the bottom of home and of the end screen, never during a ride (Nick, 8.12.).
  static const bool bannersOn = true;
}
