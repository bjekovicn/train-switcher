import 'dart:math' as math;

import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_summary.dart';

/// The daily missions: 3 a day, the same for the whole day, picked by the date. Each one done gives a
/// star (stars unlock locomotives in the garage, version 1.2). [sum] missions add up over the day's
/// games; the others need one game.
enum DailyMission {
  passengers(60, sum: true),
  shields(2, sum: true),
  speed(180),
  combo(10),
  tunnels(3, sum: true),
  gifts(5, sum: true),
  baits(2, sum: true),
  score(1500),
  junction(30),
  games(3, sum: true),
  distance(5, sum: true);

  const DailyMission(this.goal, {this.sum = false});

  final int goal;
  final bool sum;

  /// What [game] adds to this mission (or reaches, for a one-game mission).
  double valueOf(RideSummary game) => switch (this) {
    passengers => game.passengers.toDouble(),
    shields => (game.giftKinds[GiftKind.shield] ?? 0).toDouble(),
    speed => game.maxKmh.toDouble(),
    combo => game.bestStreak.toDouble(),
    tunnels => game.tunnels.toDouble(),
    gifts => game.gifts.toDouble(),
    baits => game.baitsAvoided.toDouble(),
    score => game.score.toDouble(),
    junction => game.junction.toDouble(),
    games => 1,
    distance => game.km,
  };

  /// Progress after [game] when it was [before].
  double after(double before, RideSummary game) {
    final double v = valueOf(game);
    return sum ? before + v : math.max(before, v);
  }

  /// The 3 missions of day [day] (days since the epoch).
  static List<DailyMission> of(int day) {
    final math.Random r = math.Random(day * 7919 + 17);
    final List<DailyMission> pool = List.of(values);
    return [for (int i = 0; i < 3; i++) pool.removeAt(r.nextInt(pool.length))];
  }
}

/// One of today's missions and how far the player is.
class MissionProgress {
  const MissionProgress(this.mission, this.value);

  final DailyMission mission;
  final double value;

  bool get done => value >= mission.goal;
}
