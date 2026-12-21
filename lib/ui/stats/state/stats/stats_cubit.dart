import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/scores/domain/entities/game_mode.dart';
import '/app/scores/domain/repositories/score_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/ui/stats/state/stats/stats_state.dart';

/// The statistics screen: totals of every ride game on this phone and the best score.
@injectable
class StatsCubit extends Cubit<StatsState> {
  StatsCubit(StatsRepository stats, ScoreRepository scores)
    : super(StatsState(stats: stats.stats, best: scores.best(GameMode.ride)));
}
