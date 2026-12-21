import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/entities/unlock_kind.dart';
import '/app/garage/domain/entities/unlock_way_entity.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';

/// Everything the milestones are measured on, gathered from the statistics and the daily missions.
class GarageProgress {
  const GarageProgress({
    this.passengers = 0,
    this.games = 0,
    this.topKmh = 0,
    this.tunnels = 0,
    this.stars = 0,
    this.week = false,
    this.junction = 0,
  });

  /// The lifetime statistics, the stars of the daily missions and whether day 7 of the daily reward was taken.
  factory GarageProgress.of(PlayerStatsEntity stats, {required int stars, required bool week, int junction = 0}) =>
      GarageProgress(
        passengers: stats.passengers,
        games: stats.games,
        topKmh: stats.topKmh,
        tunnels: stats.tunnels,
        stars: stars,
        week: week,
        junction: junction,
      );

  final int passengers;
  final int games;
  final int topKmh;
  final int tunnels;
  final int stars;
  final bool week;

  /// Junction chapters cleared.
  final int junction;

  /// Progress towards [kind]; [owned] counts for [UnlockKind.others].
  int value(UnlockKind kind, Set<Locomotive> owned) => switch (kind) {
    UnlockKind.passengers => passengers,
    UnlockKind.games => games,
    UnlockKind.topKmh => topKmh,
    UnlockKind.tunnels => tunnels,
    UnlockKind.stars => stars,
    UnlockKind.week => week ? 1 : 0,
    UnlockKind.others => owned.where((l) => l.unlock.isNotEmpty && l != Locomotive.gold && !l.fromJunction).length,
    UnlockKind.junction => junction,
  };

  /// The way of [loco] closest to done, with its progress (capped at the goal).
  (UnlockWayEntity, int) closest(Locomotive loco, Set<Locomotive> owned) {
    UnlockWayEntity best = loco.unlock.first;
    double k = -1;
    for (final UnlockWayEntity w in loco.unlock) {
      final double f = value(w.kind, owned) / w.goal;
      if (f > k) {
        k = f;
        best = w;
      }
    }
    final int v = value(best.kind, owned);
    return (best, v > best.goal ? best.goal : v);
  }

  /// Locomotives not in [owned] whose milestone is reached (Gold right after the others in the same game).
  List<Locomotive> reached(Set<Locomotive> owned) {
    final Set<Locomotive> have = {...owned};
    final List<Locomotive> out = [];
    for (int pass = 0; pass < 2; pass++) {
      for (final Locomotive l in Locomotive.values) {
        if (l.unlock.isEmpty || have.contains(l)) {
          continue;
        }
        if (l.unlock.any((w) => value(w.kind, have) >= w.goal)) {
          have.add(l);
          out.add(l);
        }
      }
    }
    return out;
  }
}
