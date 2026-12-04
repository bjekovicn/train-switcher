import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/ads/data/ad_ids.dart';
import '/app/ads/domain/ads_repository.dart';
import '/core/config/app_behavior_config.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

/// AdMob on Android. Consent first (UMP), then the SDK; one rewarded and one full-screen ad are kept loaded.
@LazySingleton(as: AdsRepository)
class AdsRepositoryImpl implements AdsRepository {
  AdsRepositoryImpl(this._prefs);

  static const String _sinceKey = 'ads.gamesSinceInterstitial';
  static const String _lastKey = 'ads.lastInterstitialAt';
  static const String _rewardedKey = 'ads.lastRewardedAt';
  static const String _shieldDayKey = 'ads.shieldDay';
  static const String _shieldCountKey = 'ads.shieldCount';

  /// A failed load is tried again after this long, at most [_maxRetries] times in a row.
  static const Duration _retryAfter = Duration(seconds: 45);
  static const int _maxRetries = 4;

  final SharedPreferences _prefs;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  bool _enabled = false;
  bool _privacy = false;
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
  bool get enabled => _enabled;

  @override
  bool get rewardedReady => _rewarded != null;

  @override
  bool get privacyOptionsRequired => _privacy;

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
      _privacy =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      // only the SDK's own answer counts, never a cached flag
      if (!await ConsentInformation.instance.canRequestAds()) {
        _changes.add(null);
        return right(unit);
      }
      await MobileAds.instance.initialize();
      _enabled = true;
      _loadRewarded();
      _loadInterstitial();
      _changes.add(null);
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }

  void _loadRewarded() {
    if (!_enabled || _rewarded != null || _loadingRewarded) {
      return;
    }
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewardedRetries = 0;
          _rewarded = ad;
          _changes.add(null);
        },
        onAdFailedToLoad: (_) {
          _loadingRewarded = false;
          if (++_rewardedRetries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _loadRewarded);
          }
        },
      ),
    );
  }

  void _loadInterstitial() {
    if (!_enabled || _interstitial != null || _loadingInterstitial) {
      return;
    }
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialRetries = 0;
          _interstitial = ad;
        },
        onAdFailedToLoad: (_) {
          _loadingInterstitial = false;
          if (++_interstitialRetries <= _maxRetries) {
            Future<void>.delayed(_retryAfter, _loadInterstitial);
          }
        },
      ),
    );
  }

  @override
  Future<bool> showRewarded() async {
    final RewardedAd? ad = _rewarded;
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
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    final bool ok = await closed.future;
    if (ok) {
      await _prefs.setInt(_rewardedKey, _now);
    }
    _loadRewarded();
    _changes.add(null);
    return ok;
  }

  @override
  Future<void> gameEnded() => _prefs.setInt(_sinceKey, (_prefs.getInt(_sinceKey) ?? 0) + 1);

  bool _interstitialDue(int games) {
    final int now = _now;
    return games > AppBehaviorConfig.gamesBeforeAd &&
        (_prefs.getInt(_sinceKey) ?? 0) >= AppBehaviorConfig.gamesBetweenAds &&
        now - (_prefs.getInt(_lastKey) ?? 0) >= AppBehaviorConfig.adGap.inMilliseconds &&
        now - (_prefs.getInt(_rewardedKey) ?? 0) >= AppBehaviorConfig.adAfterRewarded.inMilliseconds;
  }

  @override
  Future<void> showInterstitialIfDue({required int games}) async {
    final InterstitialAd? ad = _interstitial;
    if (!_enabled || !_interstitialDue(games)) {
      return;
    }
    if (ad == null) {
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
    await ad.show();
    await closed.future;
    _loadInterstitial();
  }

  @override
  int get shieldsLeftToday {
    final int used = _prefs.getInt(_shieldDayKey) == _today ? _prefs.getInt(_shieldCountKey) ?? 0 : 0;
    return (AppBehaviorConfig.shieldAdsPerDay - used).clamp(0, AppBehaviorConfig.shieldAdsPerDay);
  }

  @override
  Future<void> shieldUsed() async {
    final int left = shieldsLeftToday;
    await _prefs.setInt(_shieldDayKey, _today);
    await _prefs.setInt(_shieldCountKey, AppBehaviorConfig.shieldAdsPerDay - left + 1);
    _changes.add(null);
  }

  @override
  Future<Either<Failure, Unit>> showPrivacyOptions() async {
    try {
      final Completer<void> closed = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((_) => closed.isCompleted ? null : closed.complete());
      await closed.future;
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }
}
