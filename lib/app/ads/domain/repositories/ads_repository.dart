import 'package:fpdart/fpdart.dart';

import '/app/ads/domain/entities/ad_place.dart';
import '/app/ads/domain/events/ad_event.dart';
import '/core/error_handling/failure.dart';

/// AdMob from version 1.1 (Nick, 3.12.): rewarded ads only when the player picks one (continue with
/// 1 life, double the daily reward, a power-up for the stash) and a full-screen ad between games now and then.
/// Never during a ride, never in the tutorial. From 8.12. also a banner on home and the end screen and a "gift for your
/// stash" rewarded ad on the end screen (Nick).
abstract interface class AdsRepository {
  /// Asks for consent (UMP) on every launch, then starts the Mobile Ads SDK when consent allows ads.
  Future<Either<Failure, Unit>> initialize();

  /// While on, the ads SDK is not started and no ad is loaded (consent is still asked). For a new player it is on until
  /// the first game ends or its screen closes: no ad is shown before that, and starting the SDK works on the main
  /// thread just when the first ride starts.
  void hold({required bool on});

  /// Fires when ads become available or a rewarded ad finishes loading.
  Stream<void> get changes;

  /// What happens to the ads, for Analytics (`LogAdEvents`). Delivered at once, so the events keep their time and order.
  Stream<AdEvent> get events;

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

  /// "Free power-up for your stash" rewarded ads left today.
  int get stashAdsLeftToday;

  Future<void> stashAdUsed();

  /// "Gift for your stash" rewarded ads left today on the end screen.
  int get endGiftsLeftToday;

  Future<void> endGiftUsed();

  /// The banner ad unit to show on home and the end screen, or null when there are no banners (no consent, no SDK,
  /// or switched off in Remote Config).
  String? get bannerUnit;

  /// Revenue of one banner impression at [place] (`home`, `ride_end`), for Analytics.
  void bannerPaid({
    required String place,
    required int valueMicros,
    required String currency,
    required String precision,
  });

  /// The settings screen shows "Ad privacy" (EEA/UK).
  bool get privacyOptionsRequired;

  Future<Either<Failure, Unit>> showPrivacyOptions();
}
