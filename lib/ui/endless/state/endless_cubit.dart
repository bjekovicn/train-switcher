import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/app/endless/domain/events/endless_event.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/scores/domain/entities/game_mode.dart';
import '/app/scores/domain/repositories/scores_repository.dart';
import '/ui/endless/state/endless_state.dart';

/// Runs the endless simulation: the screen calls [tick] every frame and [tapAt] on a tap.
@injectable
class EndlessCubit extends Cubit<EndlessState> {
  EndlessCubit(this._sounds, this._scores) : super(const EndlessState()) {
    _start();
  }

  final AudioRepository _sounds;
  final ScoresRepository _scores;
  late EndlessGame game;

  /// Wall clock seconds, for lever swings and pulses.
  double now = 0;
  final Map<String, (double, int)> flips = {};
  double _overAt = -1;
  bool _expressSound = false;

  void _start() {
    game = EndlessGame();
    flips.clear();
    _overAt = -1;
    emit(
      EndlessState(
        lives: game.lives,
        maxLives: game.cfg.lives,
        best: _scores.best(GameMode.endless),
        bannerId: state.bannerId,
      ),
    );
  }

  void restart() => _start();

  void pause() {
    if (!state.over) {
      emit(state.copyWith(paused: true));
    }
  }

  void resume() => emit(state.copyWith(paused: false));

  void tapAt(double x, double y) {
    if (state.paused || state.over || game.mode == EndlessMode.morph || game.mode == EndlessMode.over) {
      return;
    }
    final String? sw = game.map.switchAt(x, y, 48);
    if (sw != null) {
      flips[sw] = (now, game.switches[sw] ?? 0);
      game.tap(sw);
    }
  }

  void tick(double dt, double wallClock) {
    now = wallClock;
    if (state.paused || state.over) {
      return;
    }
    game.update(dt);
    // While an express is announced or on the track, only its sounds play.
    final bool exclusive = game.trains.any((t) => t.type == TrainType.fast && t.state == TrainState.run);
    EndlessState next = state;
    for (final EndlessEvent e in game.events) {
      switch (e) {
        case SwitchFlipped() || IceBroken():
          if (!exclusive) {
            _sounds.play(AudioSound.lever);
          }
        case TrainLeft():
          if (!exclusive) {
            _sounds.play(AudioSound.whistle);
          }
        case ExpressAnnounced():
          _sounds.play(AudioSound.express);
        case TrainDelivered(:final int multiplier):
          if (!exclusive) {
            _sounds.play(AudioSound.values[AudioSound.ding1.index + multiplier.clamp(1, 5) - 1]);
          }
        case EndlessLifeLost(:final LifeReason reason):
          if (!exclusive) {
            _sounds.play(reason == LifeReason.crash ? AudioSound.crash : AudioSound.wrong);
          }
        case EndlessBanner(:final banner):
          if (!exclusive) {
            _sounds.play(AudioSound.banner);
          }
          next = next.copyWith(banner: banner, bannerId: next.bannerId + 1);
        case EndlessGameOver():
          _overAt = wallClock;
      }
    }
    game.events.clear();
    _expressSound = exclusive;
    next = next.copyWith(
      score: game.score,
      lives: game.lives,
      multiplier: game.multiplier,
      stageIdx: game.stageIdx,
      delivered: game.delivered,
      showHint: game.time < 8 && game.delivered == 0,
    );
    if (next != state) {
      emit(next);
    }
    if (_overAt >= 0 && wallClock - _overAt > 1.1) {
      _overAt = -2;
      _finish();
    }
  }

  bool get expressPlaying => _expressSound;

  Future<void> _finish() async {
    final bool record = (await _scores.submit(GameMode.endless, game.score)).getOrElse((_) => false);
    emit(state.copyWith(over: true, loss: game.lastLoss, isRecord: record, best: _scores.best(GameMode.endless)));
  }
}
