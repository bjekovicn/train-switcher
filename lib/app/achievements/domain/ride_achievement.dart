import '/app/ride/domain/ride_summary.dart';
import '/app/stats/domain/player_stats.dart';

/// The 17 Play Games achievements (1,000 points, plan Faza B). Names, descriptions, icons and points
/// live in Play Console; the game only knows the goal and how far the player is. Incremental ones send
/// the total from the statistics, so nothing is counted twice and earlier games count too.
enum RideAchievement {
  firstRide(1),
  switchman(25),
  fullCombo(20),
  flawless(50),
  express(200),
  lightning(300),
  railRocket(400),
  mole(10, incremental: true),
  giftHunter(50, incremental: true),
  notFooled(10, incremental: true),
  passengers1000(1000, incremental: true),
  nationalLine(10000, incremental: true),
  fourDigits(1000),
  bigLeague(10000),
  fourTracks(45),
  luckyOne(3),
  packedPlatform(10);

  const RideAchievement(this.goal, {this.incremental = false});

  /// The value that unlocks it, and whether Play Games shows the steps (incremental).
  final int goal;
  final bool incremental;

  /// Progress after [game], with [totals] already including that game.
  int progress(RideSummary game, PlayerStats totals) => switch (this) {
    firstRide => game.stations > 0 ? 1 : 0,
    switchman => game.stations,
    fullCombo || flawless => game.bestStreak,
    express || lightning || railRocket => game.maxKmh,
    mole => totals.tunnels,
    giftHunter => totals.gifts,
    notFooled => totals.baitsAvoided,
    passengers1000 || nationalLine => totals.passengers,
    fourDigits || bigLeague => game.score,
    fourTracks => game.junction,
    luckyOne => game.shieldSaves,
    packedPlatform => game.maxMagnet,
  };
}
