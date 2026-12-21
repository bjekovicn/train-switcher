import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/ad_policy_entity.dart';
import '/core/config/app_behavior_config.dart';
import '/core/diagnostics/diagnostics.dart';

/// Ad and reminder timing from Firebase Remote Config (Nick, 7.12.), for A/B tests. The defaults are [AppBehaviorConfig]; a value
/// outside its range (a mistake in the console) is moved to the nearest end.
@lazySingleton
class AdPolicyRemoteConfigService {
  static const String _first = 'inter_first_after_rides';
  static const String _every = 'inter_every_rides';
  static const String _gap = 'inter_min_gap_s';
  static const String _afterReward = 'inter_after_reward_s';
  // the key keeps its first name (the offer was "start with a shield"), so the console needs no change
  static const String _stashAds = 'shield_ads_per_day';
  static const String _continue = 'continue_offer_s';
  static const String _endGifts = 'end_gift_ads_per_day';
  static const String _skipAfter = 'inter_skip_after_rewards';
  static const String _banners = 'banners_on';
  static const String _reminderFirst = 'reminder_first_after_days';
  static const String _reminderCount = 'reminder_count';

  /// Key → (default, lowest, highest).
  static final Map<String, (int, int, int)> _params = {
    _first: (AppBehaviorConfig.gamesBeforeAd, 3, 10),
    _every: (AppBehaviorConfig.gamesBetweenAds, 2, 5),
    _gap: (AppBehaviorConfig.adGap.inSeconds, 90, 600),
    _afterReward: (AppBehaviorConfig.adAfterRewarded.inSeconds, 60, 600),
    _stashAds: (AppBehaviorConfig.stashAdsPerDay, 1, 5),
    _continue: (AppBehaviorConfig.continueOffer.inSeconds, 4, 8),
    _endGifts: (AppBehaviorConfig.endGiftAdsPerDay, 0, 5),
    _skipAfter: (AppBehaviorConfig.interSkipAfterRewards, 0, 10),
    _banners: (AppBehaviorConfig.bannersOn ? 1 : 0, 0, 1),
    _reminderFirst: (AppBehaviorConfig.reminderFirstAfterDays, 2, 7),
    _reminderCount: (AppBehaviorConfig.reminderCount, 0, 3),
  };

  AdPolicyEntity _policy = _build((key) => _params[key]!.$1);
  bool _started = false;

  /// The timing in force for this launch.
  AdPolicyEntity get policy => _policy;

  static AdPolicyEntity _build(int Function(String key) read) {
    int v(String key) {
      final (_, int lo, int hi) = _params[key]!;
      return read(key).clamp(lo, hi);
    }

    return AdPolicyEntity(
      interFirstAfterRides: v(_first),
      interEveryRides: v(_every),
      interMinGap: Duration(seconds: v(_gap)),
      interAfterReward: Duration(seconds: v(_afterReward)),
      stashAdsPerDay: v(_stashAds),
      continueOffer: Duration(seconds: v(_continue)),
      endGiftAdsPerDay: v(_endGifts),
      interSkipAfterRewards: v(_skipAfter),
      bannersOn: v(_banners) == 1,
      reminderFirstAfterDays: v(_reminderFirst),
      reminderCount: v(_reminderCount),
    );
  }

  /// Takes the values fetched last time and fetches new ones in the background. Never fails: without Firebase or the
  /// internet the defaults stay.
  Future<void> initialize() async {
    if (_started) {
      return;
    }
    _started = true;
    try {
      if (Firebase.apps.isEmpty) {
        return;
      }
      final FirebaseRemoteConfig rc = FirebaseRemoteConfig.instance;
      await rc.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(hours: 12),
        ),
      );
      await rc.setDefaults({for (final MapEntry<String, (int, int, int)> e in _params.entries) e.key: e.value.$1});
      // the values fetched last time; what is fetched now counts from the next launch
      await rc.activate();
      _policy = _build((key) => rc.getInt(key));
      unawaited(
        rc.fetch().catchError((Object e) {
          Diagnostics.log('remote config', 'fetch: $e');
        }),
      );
    } catch (e, st) {
      Diagnostics.report(e, st, reason: 'caught: remote config');
    }
  }
}
