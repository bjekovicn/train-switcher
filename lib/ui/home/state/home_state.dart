import 'package:equatable/equatable.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/ui/home/state/home_tab.dart';

enum LeaderboardStatus { loading, ready, notConfigured, notSignedIn, offline, unavailable }

class HomeState extends Equatable {
  const HomeState({
    this.tab = HomeTab.home,
    this.best = 0,
    this.status = LeaderboardStatus.loading,
    this.top,
    this.rewardDue,
    this.rewardDay = 0,
    this.streak = 0,
    this.streakSave,
    this.stash = const {},
    this.canSwap = false,
    this.allDone = false,
    this.missions = const [],
    this.stars = 0,
    this.adsOn = false,
    this.stashAds = 0,
    this.loco = Locomotive.classic,
    this.garageDot = false,
    this.junctionDaily = false,
    this.banner,
  });

  /// Open in the navigation bar.
  final HomeTab tab;

  /// Best points on this device.
  final int best;
  final LeaderboardStatus status;

  /// The all-time top 20 and the player's own place; null until loaded.
  final LeaderboardTopEntity? top;

  /// Daily reward: the day waiting to be taken (shown once the tutorial game is behind), or null; the
  /// day taken today; the streak shown on home; the day a rewarded ad would keep after one missed day.
  final int? rewardDue;
  final int rewardDay;
  final int streak;
  final int? streakSave;

  /// Items in the stash, turned on during a ride.
  final Map<GiftKind, int> stash;

  /// Today's missions, stars from every mission and chest, whether one mission can still be swapped today, and
  /// whether all three are done.
  final List<MissionProgressEntity> missions;
  final int stars;
  final bool canSwap;
  final bool allDone;

  /// Ads can play (consent given, SDK running): "Double it" on the daily reward.
  final bool adsOn;

  /// "Free power-up for your stash" ads left today; 0 hides the link (no ads, or the tutorial ahead).
  final int stashAds;

  /// The garage locomotive that drives, and whether a new one waits to be looked at (a red dot).
  final Locomotive loco;
  final bool garageDot;

  /// Today's Junction daily level is not cleared yet (a hint on the Junction button).
  final bool junctionDaily;

  /// The banner ad unit at the bottom (after the tutorial game), or null for none.
  final String? banner;

  HomeState copyWith({
    HomeTab? tab,
    int? best,
    LeaderboardStatus? status,
    LeaderboardTopEntity? top,
    int? Function()? rewardDue,
    int? rewardDay,
    int? streak,
    int? Function()? streakSave,
    Map<GiftKind, int>? stash,
    bool? canSwap,
    bool? allDone,
    List<MissionProgressEntity>? missions,
    int? stars,
    bool? adsOn,
    int? stashAds,
    Locomotive? loco,
    bool? garageDot,
    bool? junctionDaily,
    String? Function()? banner,
  }) => HomeState(
    tab: tab ?? this.tab,
    best: best ?? this.best,
    status: status ?? this.status,
    top: top ?? this.top,
    rewardDue: rewardDue == null ? this.rewardDue : rewardDue(),
    rewardDay: rewardDay ?? this.rewardDay,
    streak: streak ?? this.streak,
    streakSave: streakSave == null ? this.streakSave : streakSave(),
    stash: stash ?? this.stash,
    canSwap: canSwap ?? this.canSwap,
    allDone: allDone ?? this.allDone,
    missions: missions ?? this.missions,
    stars: stars ?? this.stars,
    adsOn: adsOn ?? this.adsOn,
    stashAds: stashAds ?? this.stashAds,
    loco: loco ?? this.loco,
    garageDot: garageDot ?? this.garageDot,
    junctionDaily: junctionDaily ?? this.junctionDaily,
    banner: banner == null ? this.banner : banner(),
  );

  @override
  List<Object?> get props => [
    tab,
    best,
    status,
    top,
    rewardDue,
    rewardDay,
    streak,
    streakSave,
    stash,
    canSwap,
    allDone,
    missions,
    stars,
    adsOn,
    stashAds,
    loco,
    garageDot,
    junctionDaily,
    banner,
  ];
}
