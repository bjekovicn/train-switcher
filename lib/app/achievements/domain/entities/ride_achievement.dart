import '/app/ride/domain/entities/ride_summary.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';

/// The 17 Play Games achievements (1,000 points, plan Faza B). Names, descriptions, icons and points
/// live in Play Console; the game only knows the goal and how far the player is. Incremental ones send
/// the total from the statistics, so nothing is counted twice and earlier games count too.
enum RideAchievement {
  // goals grow step by step (Nick, 9.12.): some come on the first day, some in about 3, 5 and 10 days, a month, two
  // months (about 5 games a day); the two hidden ones are luck
  firstRide(1),
  switchman(40),
  fullCombo(30),
  flawless(100),
  express(200),
  lightning(300),
  railRocket(400),
  mole(30, incremental: true),
  giftHunter(300, incremental: true),
  notFooled(50, incremental: true),
  passengers5000(5000, incremental: true),
  nationalLine(30000, incremental: true, playSteps: 10000),
  fourDigits(3000),
  bigLeague(15000),
  fourTracks(75),
  luckyOne(3),
  packedPlatform(10);

  const RideAchievement(this.goal, {this.incremental = false, int? playSteps}) : playSteps = playSteps ?? goal;

  /// The value that unlocks it, and whether Play Games shows the steps (incremental).
  final int goal;
  final bool incremental;

  /// Steps of an incremental one in Play Console, which allows at most 10,000: progress is scaled to them.
  final int playSteps;

  /// The steps Play Games gets for a [progress] in game units.
  int stepsFor(int progress) => progress * playSteps ~/ goal;

  /// Progress after [game], with [totals] already including that game.
  int progress(RideSummary game, PlayerStatsEntity totals) => switch (this) {
    firstRide => game.stations > 0 ? 1 : 0,
    switchman => game.stations,
    fullCombo || flawless => game.bestStreak,
    express || lightning || railRocket => game.maxKmh,
    mole => totals.tunnels,
    giftHunter => totals.gifts,
    notFooled => totals.baitsAvoided,
    passengers5000 || nationalLine => totals.passengers,
    fourDigits || bigLeague => game.score,
    fourTracks => game.junction,
    luckyOne => game.shieldSaves,
    packedPlatform => game.maxMagnet,
  };
}
