import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/common/domain/game_mode.dart';
import '/app/leaderboard/domain/leaderboard_repository.dart';
import '/app/leaderboard/domain/leaderboard_top.dart';
import '/app/scores/domain/score_repository.dart';
import '/core/error_handling/failure.dart';
import '/ui/home/state/home/home_state.dart';

/// Home screen: the best score on this device and the all-time leaderboard (top 20 and the player's own place).
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._scores, this._leaderboard) : super(const HomeState()) {
    emit(state.copyWith(best: _scores.best(GameMode.ride)));
    signIn();
  }

  final ScoreRepository _scores;
  final LeaderboardRepository _leaderboard;

  /// Signs in (automatic at start, or from the button) and loads the leaderboard.
  Future<void> signIn() async {
    if (!_leaderboard.isConfigured) {
      emit(state.copyWith(status: LeaderboardStatus.notConfigured));
      return;
    }
    emit(state.copyWith(status: LeaderboardStatus.loading));
    final Either<Failure, Unit> r = await _leaderboard.signIn();
    if (isClosed) {
      return;
    }
    await r.match((f) async => emit(state.copyWith(status: _statusOf(f))), (_) => _load());
  }

  /// After a game: the new best and fresh lists.
  Future<void> refresh() async {
    emit(state.copyWith(best: _scores.best(GameMode.ride)));
    if (state.status == LeaderboardStatus.ready) {
      await _load();
    } else if (state.status != LeaderboardStatus.notConfigured) {
      await signIn();
    }
  }

  Future<void> _load() async {
    emit(state.copyWith(status: LeaderboardStatus.loading));
    final Either<Failure, LeaderboardTop> r = await _leaderboard.top();
    if (isClosed) {
      return;
    }
    r.match(
      (f) => emit(state.copyWith(status: _statusOf(f))),
      (top) => emit(state.copyWith(status: LeaderboardStatus.ready, top: top)),
    );
  }

  LeaderboardStatus _statusOf(Failure f) => switch (f.type) {
    FailureType.notConfigured => LeaderboardStatus.notConfigured,
    FailureType.notSignedIn => LeaderboardStatus.notSignedIn,
    _ => LeaderboardStatus.offline,
  };
}
