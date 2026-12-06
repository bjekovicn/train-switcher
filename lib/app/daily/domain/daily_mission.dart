import 'dart:math' as math;

import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_summary.dart';

/// The kinds of daily mission, each with an easy, a medium and a hard goal. Every day brings one of each
/// difficulty, picked by the date; a mission gives 1, 2 or 3 stars. [sum] missions add up over the day's games; the
/// others need one game.
enum DailyMission {
  passengers([30, 60, 120], sum: true),
  shields([2, 3, 4], sum: true),
  speed([150, 180, 220]),
  combo([5, 10, 15]),
  tunnels([2, 3, 6], sum: true),
  gifts([3, 5, 10], sum: true),
  baits([2, 3, 5], sum: true),
  score([800, 1500, 3000]),
  junction([20, 30, 45]),
  games([2, 3, 5], sum: true),
  distance([3, 5, 10], sum: true);

  const DailyMission(this.goals, {this.sum = false});

  /// Easy, medium and hard goal. For [combo] it is the streak; the text shows the multiplier.
  final List<int> goals;
  final bool sum;

  /// The combo multiplier a [combo] goal stands for (a new multiplier every 5 right stations).
  static int comboOf(num streak) => 1 + streak ~/ 5;

  /// What [game] adds to this mission (or reaches, for a one-game mission). A game still running ([live]) is not a
  /// played game yet.
  double valueOf(RideSummary game, {bool live = false}) => switch (this) {
    passengers => game.passengers.toDouble(),
    shields => (game.giftKinds[GiftKind.shield] ?? 0).toDouble(),
    speed => game.maxKmh.toDouble(),
    combo => game.bestStreak.toDouble(),
    tunnels => game.tunnels.toDouble(),
    gifts => game.gifts.toDouble(),
    baits => game.baitsAvoided.toDouble(),
    score => game.score.toDouble(),
    junction => game.junction.toDouble(),
    games => live ? 0 : 1,
    distance => game.km,
  };

  /// Progress after [game] when it was [before].
  double after(double before, RideSummary game, {bool live = false}) {
    final double v = valueOf(game, live: live);
    return sum ? before + v : math.max(before, v);
  }

  /// The 3 missions of day [day] (days since the epoch): easy, medium, hard, 3 different kinds.
  static List<MissionPick> of(int day) {
    final math.Random r = math.Random(day * 7919 + 17);
    final List<DailyMission> pool = List.of(values);
    return [for (int tier = 0; tier < 3; tier++) MissionPick(pool.removeAt(r.nextInt(pool.length)), tier)];
  }
}

/// One of today's missions: its kind and difficulty (0 easy, 1 medium, 2 hard).
class MissionPick {
  const MissionPick(this.mission, this.tier);

  final DailyMission mission;
  final int tier;

  int get goal => mission.goals[tier];

  /// Stars it gives: 1, 2 or 3.
  int get stars => tier + 1;
}

/// One of today's missions and how far the player is.
class MissionProgress {
  const MissionProgress(this.pick, this.value);

  final MissionPick pick;
  final double value;

  DailyMission get mission => pick.mission;
  int get goal => pick.goal;
  int get stars => pick.stars;
  bool get done => value >= goal;

  @override
  bool operator ==(Object other) =>
      other is MissionProgress && other.mission == mission && other.pick.tier == pick.tier && other.value == value;

  @override
  int get hashCode => Object.hash(mission, pick.tier, value);
}

/// What a finished game did to today's missions: the ones it completed, and the stash item for completing all three
/// (null when not now).
class MissionsResult {
  const MissionsResult({this.done = const [], this.bonus});

  final List<MissionProgress> done;
  final GiftKind? bonus;
}
