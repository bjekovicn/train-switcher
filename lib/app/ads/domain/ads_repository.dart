import 'package:fpdart/fpdart.dart';

import '/app/ads/domain/ad_place.dart';
import '/core/error_handling/failure.dart';

/// AdMob from version 1.1 (Nick, 3.12.): rewarded ads only when the player picks one (continue with
/// 1 life, double the daily reward, start with a shield) and a full-screen ad between games now and then.
/// Never during a ride, never in the tutorial, no banners.
abstract interface class AdsRepository {
  /// Asks for consent (UMP) on every launch, then starts the Mobile Ads SDK when consent allows ads.
  Future<Either<Failure, Unit>> initialize();

  /// Fires when ads become available or a rewarded ad finishes loading.
  Stream<void> get changes;

  /// Consent allows ads and the SDK is running.
  bool get enabled;

  /// A rewarded ad is loaded and can be shown at once.
  bool get rewardedReady;

  /// Shows a rewarded ad the player picked at [place]; true only when it was watched to the reward.
  Future<bool> showRewarded(AdPlace place);

  /// A game ended (counts toward the next full-screen ad).
  Future<void> gameEnded();

  /// Between games: shows a full-screen ad when one is due ([games] finished on this phone so far)
  /// and returns once it is closed. Returns at once when none is due.
  Future<void> showInterstitialIfDue({required int games});

  /// How long "Continue with 1 life" stays on screen.
  Duration get continueOffer;

  /// "Start with a shield" rewarded ads left today.
  int get shieldsLeftToday;

  Future<void> shieldUsed();

  /// The settings screen shows "Ad privacy" (EEA/UK).
  bool get privacyOptionsRequired;

  Future<Either<Failure, Unit>> showPrivacyOptions();
}
