import 'package:equatable/equatable.dart';

import '/app/daily/domain/daily_mission.dart';
import '/app/leaderboard/domain/leaderboard_top.dart';
import '/app/ride/domain/ride_event.dart';

enum LeaderboardStatus { loading, ready, notConfigured, notSignedIn, offline, unavailable }

class HomeState extends Equatable {
  const HomeState({
    this.best = 0,
    this.status = LeaderboardStatus.loading,
    this.errorDetail,
    this.top,
    this.rewardDue,
    this.rewardDay = 0,
    this.bonus = const [],
    this.missions = const [],
    this.stars = 0,
    this.adsOn = false,
    this.shieldAds = 0,
  });

  /// Best points on this device.
  final int best;
  final LeaderboardStatus status;

  /// The all-time top 20 and the player's own place; null until loaded.
  final LeaderboardTop? top;

  /// Why the leaderboard could not load (the Play Games error code), shown small under the message.
  final String? errorDetail;

  /// Daily reward: the day waiting to be taken (shown once the tutorial game is behind), or null; the
  /// day taken today; the bonus waiting for the next game.
  final int? rewardDue;
  final int rewardDay;
  final List<RideBonus> bonus;

  /// Today's missions, and stars from every mission done.
  final List<MissionProgress> missions;
  final int stars;

  /// Ads can play (consent given, SDK running): "Double it" on the daily reward.
  final bool adsOn;

  /// "Start with a shield" ads left today; 0 hides the link (no ads, the tutorial ahead, or a bonus waiting).
  final int shieldAds;

  HomeState copyWith({
    int? best,
    LeaderboardStatus? status,
    LeaderboardTop? top,
    String? Function()? errorDetail,
    int? Function()? rewardDue,
    int? rewardDay,
    List<RideBonus>? bonus,
    List<MissionProgress>? missions,
    int? stars,
    bool? adsOn,
    int? shieldAds,
  }) => HomeState(
    best: best ?? this.best,
    status: status ?? this.status,
    top: top ?? this.top,
    errorDetail: errorDetail == null ? this.errorDetail : errorDetail(),
    rewardDue: rewardDue == null ? this.rewardDue : rewardDue(),
    rewardDay: rewardDay ?? this.rewardDay,
    bonus: bonus ?? this.bonus,
    missions: missions ?? this.missions,
    stars: stars ?? this.stars,
    adsOn: adsOn ?? this.adsOn,
    shieldAds: shieldAds ?? this.shieldAds,
  );

  @override
  List<Object?> get props => [
    best,
    status,
    top,
    errorDetail,
    rewardDue,
    rewardDay,
    bonus,
    missions,
    stars,
    adsOn,
    shieldAds,
  ];
}
