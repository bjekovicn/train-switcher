import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/ad_policy_entity.dart';
import '/core/config/app_behavior_config.dart';
import '/core/diagnostics/diagnostics.dart';

/// Ad and reminder timing from Firebase Remote Config (Nick, 7.12.). Remote Config decides (Nick, 29.12.): the game
/// takes its values as they are, without limits of its own. [AppBehaviorConfig] holds only the defaults, for a value
/// that has not arrived or that cannot work (not a number, or below [_params]' lowest).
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

  /// Key → (default, the lowest value that means anything: a negative count would crash the game).
  static final Map<String, (int, int)> _params = {
    _first: (AppBehaviorConfig.gamesBeforeAd, 0),
    _every: (AppBehaviorConfig.gamesBetweenAds, 0),
    _gap: (AppBehaviorConfig.adGap.inSeconds, 0),
    _afterReward: (AppBehaviorConfig.adAfterRewarded.inSeconds, 0),
    _stashAds: (AppBehaviorConfig.stashAdsPerDay, 0),
    _continue: (AppBehaviorConfig.continueOffer.inSeconds, 0),
    _endGifts: (AppBehaviorConfig.endGiftAdsPerDay, 0),
    _skipAfter: (AppBehaviorConfig.interSkipAfterRewards, 0),
    _banners: (AppBehaviorConfig.bannersOn ? 1 : 0, 0),
    _reminderFirst: (AppBehaviorConfig.reminderFirstAfterDays, 1),
    _reminderCount: (AppBehaviorConfig.reminderCount, 0),
  };

  AdPolicyEntity _policy = _build((_) => null);
  bool _started = false;

  /// The timing in force for this launch.
  AdPolicyEntity get policy => _policy;

  static AdPolicyEntity _build(String? Function(String key) read) {
    int v(String key) {
      final (int byDefault, int lowest) = _params[key]!;
      final int? value = num.tryParse(read(key) ?? '')?.toInt();
      return value == null || value < lowest ? byDefault : value;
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
      bannersOn: v(_banners) > 0,
      reminderFirstAfterDays: v(_reminderFirst),
      reminderCount: v(_reminderCount),
    );
  }

  /// Takes the values fetched last time and fetches new ones in the background; they count as soon as they arrive, so
  /// also in a new player's first session ([onChanged] tells that the policy may be different). Never fails: without
  /// Firebase or the internet the last known values or the defaults stay.
  Future<void> initialize({required void Function() onChanged}) async {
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
      await rc.setDefaults({for (final MapEntry<String, (int, int)> e in _params.entries) e.key: e.value.$1});
      // the values fetched last time, at once
      await rc.activate();
      _policy = _build(rc.getString);
      unawaited(_refresh(rc, onChanged));
    } catch (e, st) {
      Diagnostics.report(e, st, reason: 'caught: remote config');
    }
  }

  Future<void> _refresh(FirebaseRemoteConfig rc, void Function() onChanged) async {
    try {
      if (await rc.fetchAndActivate()) {
        _policy = _build(rc.getString);
        onChanged();
      }
    } catch (e) {
      Diagnostics.log('remote config', 'fetch: $e');
    }
  }
}
