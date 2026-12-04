import 'package:equatable/equatable.dart';

import '/app/daily/domain/daily_mission.dart';
import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_period.dart';
import '/app/ride/domain/ride_event.dart';

enum LeaderboardStatus { loading, ready, notConfigured, notSignedIn, offline, unavailable }

class HomeState extends Equatable {
  const HomeState({
    this.best = 0,
    this.period = LeaderboardPeriod.week,
    this.status = LeaderboardStatus.loading,
    this.entries = const {},
    this.rewardDue,
    this.rewardDay = 0,
    this.bonus = const [],
    this.missions = const [],
    this.stars = 0,
  });

  /// Best points on this device.
  final int best;
  final LeaderboardPeriod period;
  final LeaderboardStatus status;
  final Map<LeaderboardPeriod, List<LeaderboardEntry>> entries;

  /// Daily reward: the day waiting to be taken (shown once the tutorial game is behind), or null; the
  /// day taken today; the bonus waiting for the next game.
  final int? rewardDue;
  final int rewardDay;
  final List<RideBonus> bonus;

  /// Today's missions, and stars from every mission done.
  final List<MissionProgress> missions;
  final int stars;

  List<LeaderboardEntry> get shown => entries[period] ?? const [];

  HomeState copyWith({
    int? best,
    LeaderboardPeriod? period,
    LeaderboardStatus? status,
    Map<LeaderboardPeriod, List<LeaderboardEntry>>? entries,
    int? Function()? rewardDue,
    int? rewardDay,
    List<RideBonus>? bonus,
    List<MissionProgress>? missions,
    int? stars,
  }) => HomeState(
    best: best ?? this.best,
    period: period ?? this.period,
    status: status ?? this.status,
    entries: entries ?? this.entries,
    rewardDue: rewardDue == null ? this.rewardDue : rewardDue(),
    rewardDay: rewardDay ?? this.rewardDay,
    bonus: bonus ?? this.bonus,
    missions: missions ?? this.missions,
    stars: stars ?? this.stars,
  );

  @override
  List<Object?> get props => [best, period, status, entries, rewardDue, rewardDay, bonus, missions, stars];
}
