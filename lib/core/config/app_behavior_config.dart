/// How often ads may come (Nick, 3.12.). Rewarded ads come only when the player picks one.
///
/// These are the defaults: Remote Config may change them within fixed ranges (Nick, 7.12.), see
/// `RemoteAdPolicyRepository`.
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

  /// "Start with a shield" rewarded ads per day.
  static const int shieldAdsPerDay = 3;

  /// How long "Continue with 1 life" stays on screen.
  static const Duration continueOffer = Duration(seconds: 5);
}
