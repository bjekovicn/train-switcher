import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/entities/ride_summary.dart';

/// Totals over every ride game on this phone, for the statistics screen, the achievements and the
/// garage. Stored on the phone only (Android restores it from the backup on a new phone).
class PlayerStatsEntity {
  const PlayerStatsEntity({
    this.games = 0,
    this.stations = 0,
    this.passengers = 0,
    this.gifts = 0,
    this.giftKinds = const {},
    this.baitsAvoided = 0,
    this.tunnels = 0,
    this.km = 0,
    this.seconds = 0,
    this.bestStreak = 0,
    this.topKmh = 0,
    this.farthestJunction = 0,
  });

  /// One game as totals.
  factory PlayerStatsEntity.ofGame(RideSummary g) => PlayerStatsEntity(
    games: 1,
    stations: g.stations,
    passengers: g.passengers,
    gifts: g.gifts,
    giftKinds: g.giftKinds,
    baitsAvoided: g.baitsAvoided,
    tunnels: g.tunnels,
    km: g.km,
    seconds: g.seconds,
    bestStreak: g.bestStreak,
    topKmh: g.maxKmh,
    farthestJunction: g.junctionsPassed,
  );

  final int games;

  /// Right stations served, and the people who got off there.
  final int stations;
  final int passengers;
  final int gifts;

  /// Gifts taken by kind (counted from version 1.1 on).
  final Map<GiftKind, int> giftKinds;
  final int baitsAvoided;
  final int tunnels;

  /// Distance on the speedometer (km/h × time).
  final double km;
  final double seconds;
  final int bestStreak;
  final int topKmh;
  final int farthestJunction;

  /// These totals plus one more [game].
  PlayerStatsEntity add(PlayerStatsEntity game) => PlayerStatsEntity(
    games: games + game.games,
    stations: stations + game.stations,
    passengers: passengers + game.passengers,
    gifts: gifts + game.gifts,
    giftKinds: {
      for (final GiftKind k in GiftKind.values)
        if ((giftKinds[k] ?? 0) + (game.giftKinds[k] ?? 0) > 0) k: (giftKinds[k] ?? 0) + (game.giftKinds[k] ?? 0),
    },
    baitsAvoided: baitsAvoided + game.baitsAvoided,
    tunnels: tunnels + game.tunnels,
    km: km + game.km,
    seconds: seconds + game.seconds,
    bestStreak: bestStreak > game.bestStreak ? bestStreak : game.bestStreak,
    topKmh: topKmh > game.topKmh ? topKmh : game.topKmh,
    farthestJunction: farthestJunction > game.farthestJunction ? farthestJunction : game.farthestJunction,
  );
}
