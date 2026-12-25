import 'package:ts3d_probe/app/ride/domain/entities/gift_kind.dart';

/// What one ride game did, for the statistics, the achievements and the daily missions.
class RideSummary {
  const RideSummary({
    this.score = 0,
    this.stations = 0,
    this.passengers = 0,
    this.bestStreak = 0,
    this.maxKmh = 0,
    this.junction = 0,
    this.junctionsPassed = 0,
    this.tunnels = 0,
    this.gifts = 0,
    this.giftKinds = const {},
    this.baitsAvoided = 0,
    this.km = 0,
    this.seconds = 0,
    this.shieldSaves = 0,
    this.maxMagnet = 0,
  });

  final int score;

  /// Right stations served, and the people who got off there.
  final int stations;
  final int passengers;
  final int bestStreak;
  final int maxKmh;

  /// Number of the junction reached (counted from the very first one), and junctions passed this game.
  final int junction;
  final int junctionsPassed;
  final int tunnels;
  final int gifts;
  final Map<GiftKind, int> giftKinds;
  final int baitsAvoided;
  final double km;
  final double seconds;

  /// Mistakes a shield took, and the most passengers a magnet pulled in at once.
  final int shieldSaves;
  final int maxMagnet;
}
