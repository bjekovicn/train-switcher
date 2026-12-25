import 'package:equatable/equatable.dart';

import '/app/stats/domain/entities/player_stats_entity.dart';

class StatsState extends Equatable {
  const StatsState({this.stats = const PlayerStatsEntity(), this.best = 0});

  final PlayerStatsEntity stats;

  /// Best score on this phone.
  final int best;

  @override
  List<Object?> get props => [stats.games, stats.seconds, best];
}
