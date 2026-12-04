/// Totals over every ride game on this phone (Faza A counts them; a later version shows them and
/// uses them for achievements and the garage). Stored on the phone only.
class PlayerStats {
  const PlayerStats({
    this.games = 0,
    this.stations = 0,
    this.passengers = 0,
    this.gifts = 0,
    this.baitsAvoided = 0,
    this.tunnels = 0,
    this.km = 0,
    this.seconds = 0,
    this.bestStreak = 0,
    this.topKmh = 0,
    this.farthestJunction = 0,
  });

  final int games;

  /// Right stations served, and the people who boarded there.
  final int stations;
  final int passengers;
  final int gifts;
  final int baitsAvoided;
  final int tunnels;

  /// Distance on the speedometer (km/h × time).
  final double km;
  final double seconds;
  final int bestStreak;
  final int topKmh;
  final int farthestJunction;

  /// These totals plus one more [game].
  PlayerStats add(PlayerStats game) => PlayerStats(
    games: games + game.games,
    stations: stations + game.stations,
    passengers: passengers + game.passengers,
    gifts: gifts + game.gifts,
    baitsAvoided: baitsAvoided + game.baitsAvoided,
    tunnels: tunnels + game.tunnels,
    km: km + game.km,
    seconds: seconds + game.seconds,
    bestStreak: bestStreak > game.bestStreak ? bestStreak : game.bestStreak,
    topKmh: topKmh > game.topKmh ? topKmh : game.topKmh,
    farthestJunction: farthestJunction > game.farthestJunction ? farthestJunction : game.farthestJunction,
  );
}
