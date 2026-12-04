import 'package:equatable/equatable.dart';

import '/app/stats/domain/player_stats.dart';

class StatsState extends Equatable {
  const StatsState({this.stats = const PlayerStats(), this.best = 0});

  final PlayerStats stats;

  /// Best score on this phone.
  final int best;

  @override
  List<Object?> get props => [stats.games, stats.seconds, best];
}
