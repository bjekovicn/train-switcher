import 'dart:math' as math;

import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/entities/ride_summary.dart';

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
}
