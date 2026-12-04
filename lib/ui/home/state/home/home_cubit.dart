import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/achievements/domain/achievements_repository.dart';
import '/app/common/domain/game_mode.dart';
import '/app/daily/domain/daily_repository.dart';
import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_period.dart';
import '/app/leaderboard/domain/leaderboard_repository.dart';
import '/app/reminder/domain/reminder_repository.dart';
import '/app/scores/domain/score_repository.dart';
import '/app/settings/domain/settings_repository.dart';
import '/app/stats/domain/stats_repository.dart';
import '/core/error_handling/failure.dart';
import '/ui/home/state/home/home_state.dart';

/// Home screen: the best score on this device, the leaderboard (this week / all time), the daily
/// reward and today's missions. It also plans the daily reminder ([reminderText] in the player's language).
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._scores,
    this._leaderboard,
    this._daily,
    this._reminder,
    this._achievements,
    this._settings,
    this._stats,
    @factoryParam this._reminderText,
  ) : super(const HomeState()) {
    emit(state.copyWith(best: _scores.best(GameMode.ride)));
    // a moment later, so the screen already listens when the daily reward comes up
    Future<void>.delayed(Duration.zero, () => isClosed ? null : _loadDaily());
    signIn();
  }

  final ScoreRepository _scores;
  final LeaderboardRepository _leaderboard;
  final DailyRepository _daily;
  final ReminderRepository _reminder;
  final AchievementsRepository _achievements;
  final SettingsRepository _settings;
  final StatsRepository _stats;
  final ReminderText? _reminderText;

  // the reward waits until the tutorial game is behind, so the first game stays a plain one
  void _loadDaily() {
    emit(
      state.copyWith(
        rewardDue: () => _settings.tutorialDone ? _daily.rewardDue : null,
        rewardDay: _daily.rewardDay,
        bonus: _daily.pendingBonus,
        missions: _daily.missions,
        stars: _daily.stars,
      ),
    );
    final ReminderText? text = _reminderText;
    if (text != null) {
      // the notification permission is asked once, after the player's first game
      _reminder.plan(text, playedToday: _daily.playedToday, askPermission: _stats.stats.games > 0);
    }
  }

  /// Takes today's reward; its bonus goes into the next game.
  Future<void> claimReward() async {
    await _daily.claimReward();
    _loadDaily();
  }

  /// Google's achievements screen; false when the achievements are not set up yet.
  Future<bool> showAchievements() async => (await _achievements.show()).isRight();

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
    await r.match((f) async => emit(state.copyWith(status: _statusOf(f))), (_) => _load(state.period));
  }

  void selectPeriod(LeaderboardPeriod p) {
    if (p == state.period) {
      return;
    }
    emit(state.copyWith(period: p));
    if (state.status == LeaderboardStatus.ready && state.entries[p] == null) {
      _load(p);
    }
  }

  /// After a game: the new best and fresh lists.
  Future<void> refresh() async {
    emit(state.copyWith(best: _scores.best(GameMode.ride), entries: const {}));
    _loadDaily();
    if (state.status == LeaderboardStatus.ready) {
      await _load(state.period);
    } else if (state.status != LeaderboardStatus.notConfigured) {
      await signIn();
    }
  }

  Future<void> _load(LeaderboardPeriod p) async {
    emit(state.copyWith(status: LeaderboardStatus.loading));
    final Either<Failure, List<LeaderboardEntry>> r = await _leaderboard.top(p);
    if (isClosed) {
      return;
    }
    r.match(
      (f) => emit(state.copyWith(status: _statusOf(f))),
      (list) => emit(state.copyWith(status: LeaderboardStatus.ready, entries: {...state.entries, p: list})),
    );
  }

  LeaderboardStatus _statusOf(Failure f) => switch (f.type) {
    FailureType.notConfigured => LeaderboardStatus.notConfigured,
    FailureType.notSignedIn => LeaderboardStatus.notSignedIn,
    FailureType.serviceUnavailable => LeaderboardStatus.unavailable,
    _ => LeaderboardStatus.offline,
  };
}
