import 'package:fpdart/fpdart.dart';

import '/app/stats/domain/player_stats.dart';
import '/core/error_handling/failure.dart';

/// Totals of every ride game on this phone.
abstract interface class StatsRepository {
  PlayerStats get stats;

  /// Adds one finished [game] (its `games` is 1) to the totals.
  Future<Either<Failure, Unit>> record(PlayerStats game);
}
