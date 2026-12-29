import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/ads/data/ad_ids.dart';
import '/app/ads/data/services/ad_policy_remote_config_service.dart';
import '/app/ads/domain/entities/ad_place.dart';
import '/app/ads/domain/entities/ad_policy_entity.dart';
import '/app/ads/domain/events/ad_event.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

/// AdMob on Android. Consent first (UMP), then the SDK; one rewarded and one full-screen ad are kept loaded.
@LazySingleton(as: AdsRepository)
class AdsRepositoryImpl implements AdsRepository {
  AdsRepositoryImpl(this._prefs, this._policies);

  static const String _sinceKey = 'ads.gamesSinceInterstitial';
  static const String _lastKey = 'ads.lastInterstitialAt';
  static const String _rewardedKey = 'ads.lastRewardedAt';
  static const String _shieldDayKey = 'ads.shieldDay';
  static const String _shieldCountKey = 'ads.shieldCount';
  static const String _giftDayKey = 'ads.endGiftDay';
  static const String _giftCountKey = 'ads.endGiftCount';
  static const String _rewardDayKey = 'ads.rewardDay';
  static const String _rewardCountKey = 'ads.rewardCount';

  /// A failed load is tried again after this long, at most [_maxRetries] times in a row.
  static const Duration _retryAfter = Duration(seconds: 45);
  static const int _maxRetries = 4;

  final SharedPreferences _prefs;
  final AdPolicyRemoteConfigService _policies;

  AdPolicyEntity get _policy => _policies.policy;

  /// Place of the rewarded ad on screen now (its revenue is logged with it).
  AdPlace? _place;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  // synchronous: an event is logged at the moment it happens, in the order it happened
  final StreamController<AdEvent> _events = StreamController<AdEvent>.broadcast(sync: true);
  bool _enabled = false;
  bool _privacy = false;
  bool _held = false;
  Completer<void>? _released;
  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  bool _loadingRewarded = false;
  bool _loadingInterstitial = false;
  int _rewardedRetries = 0;
  int _interstitialRetries = 0;

  bool get _android => !kIsWeb && Platform.isAndroid;

  int get _today {
    final DateTime n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Stream<AdEvent> get events => _events.stream;

  @override
  bool get enabled => _enabled;

  @override
  bool get rewardedReady => _rewarded != null;

  @override
  bool get privacyOptionsRequired => _privacy;

  @override
  void hold({required bool on}) {
    if (_held == on) {
      return;
    }
    _held = on;
    if (on) {
      return;
    }
    _log('released');
    _released?.complete();
    _released = null;
    _loadRewarded();
    _loadInterstitial();
  }

  @override
  Future<Either<Failure, Unit>> initialize() async {
    if (!_android) {
      return right(unit);
    }
    try {
      final Completer<void> consent = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired((_) => consent.isCompleted ? null : consent.complete()),
        (_) => consent.isCompleted ? null : consent.complete(),
      );
      await consent.future;
      _log('consent answered');
      _privacy =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      // only the SDK's own answer counts, never a cached flag
      if (!await ConsentInformation.instance.canRequestAds()) {
        _changes.add(null);
        return right(unit);
      }
      await _policies.initialize(onChanged: () => _changes.add(null));
      if (_held) {
        _log('sdk waits for the first game');
        await (_released ??= Completer<void>()).future;
      }
      _log('sdk starts');
      await MobileAds.instance.initialize();
      _log('sdk ready');
      _enabled = true;
      _loadRewarded();
      _loadInterstitial();
      _changes.add(null);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'ads.initialize'));
    }
  }

  /// A breadcrumb in the next Crashlytics report: the ads SDK works partly on the main thread, so a stall right after
  /// one of these is its doing.
  static void _log(String message) => Diagnostics.log('ads', message);

  void _loadRewarded() {
    if (!_enabled || _held || _rewarded != null || _loadingRewarded) {
      return;
    }
    _loadingRewarded = true;
    _log('rewarded loads');
    RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewardedRetries = 0;
          _log('rewarded ready');
          ad.onPaidEvent = (_, value, precision, currency) =>
              _paid('rewarded', _place?.key ?? 'unknown', value, precision, currency);
          _rewarded = ad;
          _changes.add(null);
        },
        onAdFailedToLoad: (e) {
          _loadingRewarded = false;
          _log('rewarded failed: ${e.code} ${e.message}');
          if (++_rewardedRetries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _loadRewarded);
          }
        },
      ),
    );
  }

  void _loadInterstitial() {
    if (!_enabled || _held || _interstitial != null || _loadingInterstitial) {
      return;
    }
    _loadingInterstitial = true;
    _log('interstitial loads');
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialRetries = 0;
          _log('interstitial ready');
          ad.onPaidEvent = (_, value, precision, currency) =>
              _paid('interstitial', 'ride_end', value, precision, currency);
          _interstitial = ad;
        },
        onAdFailedToLoad: (e) {
          _loadingInterstitial = false;
          _log('interstitial failed: ${e.code} ${e.message}');
          if (++_interstitialRetries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _loadInterstitial);
          }
        },
      ),
    );
  }

  void _paid(String format, String place, double valueMicros, PrecisionType precision, String currency) {
    _events.add(
      AdPaid(
        format: format,
        place: place,
        valueMicros: valueMicros.round(),
        currency: currency,
        precision: precision.name,
      ),
    );
  }

  @override
  Future<bool> showRewarded(AdPlace place) async {
    final RewardedAd? ad = _rewarded;
    _events.add(AdRewardTapped(place: place.key, ready: ad != null));
    if (ad == null) {
      _rewardedRetries = 0;
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    bool earned = false;
    final Completer<bool> closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) {
          closed.complete(earned);
        }
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) {
          closed.complete(false);
        }
      },
    );
    _place = place;
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    final bool ok = await closed.future;
    _events.add(AdRewardClosed(place: place.key, earned: ok));
    if (ok) {
      await _prefs.setInt(_rewardedKey, _now);
      await _prefs.setInt(_rewardCountKey, _rewardsToday + 1);
      await _prefs.setInt(_rewardDayKey, _today);
    }
    _loadRewarded();
    _changes.add(null);
    return ok;
  }

  @override
  Future<void> gameEnded() => _prefs.setInt(_sinceKey, (_prefs.getInt(_sinceKey) ?? 0) + 1);

  /// Rewarded ads watched to the reward today.
  int get _rewardsToday => _prefs.getInt(_rewardDayKey) == _today ? _prefs.getInt(_rewardCountKey) ?? 0 : 0;

  /// The player watched enough rewarded ads today to be spared full-screen ads until tomorrow (off when 0).
  bool get _sparedToday => _policy.interSkipAfterRewards > 0 && _rewardsToday >= _policy.interSkipAfterRewards;

  bool _interstitialDue(int games) {
    final int now = _now;
    final AdPolicyEntity p = _policy;
    return games > p.interFirstAfterRides &&
        (_prefs.getInt(_sinceKey) ?? 0) >= p.interEveryRides &&
        now - (_prefs.getInt(_lastKey) ?? 0) >= p.interMinGap.inMilliseconds &&
        now - (_prefs.getInt(_rewardedKey) ?? 0) >= p.interAfterReward.inMilliseconds;
  }

  @override
  Future<void> showInterstitialIfDue({required int games}) async {
    final InterstitialAd? ad = _interstitial;
    if (!_enabled) {
      _events.add(const AdInterstitialChecked('off'));
      return;
    }
    if (_sparedToday) {
      _events.add(const AdInterstitialChecked('spared'));
      return;
    }
    if (!_interstitialDue(games)) {
      _events.add(const AdInterstitialChecked('not_due'));
      return;
    }
    if (ad == null) {
      _events.add(const AdInterstitialChecked('not_ready'));
      _interstitialRetries = 0;
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    final Completer<void> closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) {
          closed.complete();
        }
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) {
          closed.complete();
        }
      },
    );
    await _prefs.setInt(_sinceKey, 0);
    await _prefs.setInt(_lastKey, _now);
    _events.add(const AdInterstitialChecked('shown'));
    await ad.show();
    await closed.future;
    _loadInterstitial();
  }

  @override
  Duration get continueOffer => _policy.continueOffer;

  @override
  int get stashAdsLeftToday {
    final int used = _prefs.getInt(_shieldDayKey) == _today ? _prefs.getInt(_shieldCountKey) ?? 0 : 0;
    return (_policy.stashAdsPerDay - used).clamp(0, _policy.stashAdsPerDay);
  }

  @override
  Future<void> stashAdUsed() async {
    final int left = stashAdsLeftToday;
    await _prefs.setInt(_shieldDayKey, _today);
    await _prefs.setInt(_shieldCountKey, _policy.stashAdsPerDay - left + 1);
    _changes.add(null);
  }

  @override
  int get endGiftsLeftToday {
    final int used = _prefs.getInt(_giftDayKey) == _today ? _prefs.getInt(_giftCountKey) ?? 0 : 0;
    return (_policy.endGiftAdsPerDay - used).clamp(0, _policy.endGiftAdsPerDay);
  }

  @override
  Future<void> endGiftUsed() async {
    final int used = _prefs.getInt(_giftDayKey) == _today ? _prefs.getInt(_giftCountKey) ?? 0 : 0;
    await _prefs.setInt(_giftDayKey, _today);
    await _prefs.setInt(_giftCountKey, used + 1);
    _changes.add(null);
  }

  @override
  String? get bannerUnit => _enabled && _policy.bannersOn ? AdIds.banner : null;

  @override
  void bannerPaid({
    required String place,
    required int valueMicros,
    required String currency,
    required String precision,
  }) {
    _events.add(
      AdPaid(format: 'banner', place: place, valueMicros: valueMicros, currency: currency, precision: precision),
    );
  }

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async {
    try {
      final Completer<void> closed = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((_) => closed.isCompleted ? null : closed.complete());
      await closed.future;
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'ads.showPrivacyOptions'));
    }
  }
}
