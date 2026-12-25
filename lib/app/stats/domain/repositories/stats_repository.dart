import 'package:fpdart/fpdart.dart';

import '/app/stats/domain/entities/player_stats_entity.dart';
import '/core/error_handling/failure.dart';

/// Totals of every ride game on this phone.
abstract interface class StatsRepository {
  PlayerStatsEntity get stats;

  /// Adds one finished [game] (its `games` is 1) to the totals.
  Future<Either<Failure, Unit>> record(PlayerStatsEntity game);
}
