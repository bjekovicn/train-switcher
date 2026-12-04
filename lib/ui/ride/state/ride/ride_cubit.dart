import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/domain/game_sound.dart';
import '/app/audio/domain/sound_repository.dart';
import '/app/common/domain/game_mode.dart';
import '/app/leaderboard/domain/leaderboard_repository.dart';
import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_game.dart';
import '/app/scores/domain/score_repository.dart';
import '/ui/ride/state/ride/ride_state.dart';

/// Runs the ride simulation: the screen calls [tick] every frame and [tap] on a tap.
@injectable
class RideCubit extends Cubit<RideState> {
  RideCubit(this._sounds, this._scores, this._leaderboard) : super(const RideState()) {
    _start();
  }

  final SoundRepository _sounds;
  final ScoreRepository _scores;
  final LeaderboardRepository _leaderboard;
  late RideGame game;

  /// Junction, game time and lever position before the last tap (lever swing).
  (int, double, int)? lastFlip;

  /// Car index → game time when its passengers changed.
  final Map<int, double> carFlash = {};

  /// Junction index → game time when its station was served.
  final Map<int, double> served = {};
  double? hurtAt;
  double _overAt = -1;

  /// Seconds left of each timed gift in the last frame, for the ticks of its last seconds.
  final Map<GiftKind, double> _fxLeft = {};

  /// A timed gift blinks and ticks once a second in its last this many seconds.
  static const double endingSeconds = 2;

  /// Game time of the next horn (every 18–35 s of play).
  double _hornAt = 0;
  final math.Random _rnd = math.Random();

  void _start() {
    game = RideGame();
    lastFlip = null;
    carFlash.clear();
    served.clear();
    hurtAt = null;
    _fxLeft.clear();
    _overAt = -1;
    _hornAt = 8 + _rnd.nextDouble() * 10;
    emit(
      RideState(
        lives: game.lives,
        maxLives: game.cfg.lives,
        best: _scores.best(GameMode.ride),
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

  /// Next track down (wrapping), or a given track ([arm], keyboard arrows).
  void tap([int? arm]) {
    if (state.paused || state.over || game.over) {
      return;
    }
    final Junction? j = game.active;
    if (j == null) {
      return;
    }
    final int from = j.lever;
    game.tap(arm);
    if (j.lever != from) {
      lastFlip = (j.index, game.time, from);
    }
  }

  /// A tap on a track or a sign row picks that track; anywhere else moves the lever to the next one.
  void tapAt(double x, double y) => tap(game.armAt(x, y));

  /// Up/down arrow keys: one track up or down.
  void step(int delta) {
    final Junction? j = game.active;
    if (j != null) {
      tap((j.lever + delta).clamp(0, j.arms - 1));
    }
  }

  void tick(double dt, double wallClock) {
    _sounds.music(on: !state.paused && !state.over && !game.over);
    if (state.paused || state.over) {
      return;
    }
    game.update(dt);
    if (!game.over && game.time >= _hornAt) {
      _sounds.play(GameSound.horn);
      _hornAt = game.time + 18 + _rnd.nextDouble() * 17;
    }
    RideState next = state;
    for (final RideEvent e in game.events) {
      switch (e) {
        case LeverMoved():
          _sounds.play(GameSound.lever);
        case PassengersDelivered(:final int junction, :final int car, :final int multiplier):
          _sounds.play(GameSound.values[GameSound.ding1.index + multiplier.clamp(1, 5) - 1]);
          carFlash[car] = game.time;
          served[junction] = game.time;
        case SpeedBoosted():
          _sounds.play(GameSound.boost);
          next = next.copyWith(boosts: next.boosts + 1);
        case ExtraCarLeft():
          _sounds.play(GameSound.carLeft);
        case RocketEnded():
          break;
        case GiftTaken(:final GiftKind kind):
          _sounds.play(switch (kind) {
            GiftKind.life => GameSound.gift,
            GiftKind.rocket => GameSound.rocket,
            GiftKind.shield => GameSound.shield,
            GiftKind.slow => GameSound.slow,
            GiftKind.magnet => GameSound.magnet,
            GiftKind.car => GameSound.carJoin,
          });
        case ShieldSaved():
          _sounds.play(GameSound.shieldPop);
        case MagnetPulled():
          _sounds.play(GameSound.magnet);
        case TrapSprung():
          _sounds.play(GameSound.trap);
        case RoadworksAppeared():
          _sounds.play(GameSound.warn);
        case RideLifeLost(:final RideLifeReason reason):
          _sounds.play(reason == RideLifeReason.wrongStation ? GameSound.wrong : GameSound.crash);
          hurtAt = game.time;
        case RideBanner(:final banner):
          _sounds.play(GameSound.banner);
          next = next.copyWith(banner: banner, bannerId: next.bannerId + 1);
        case RideGameOver():
          _overAt = wallClock;
      }
    }
    game.events.clear();
    next = next.copyWith(
      score: game.score,
      lives: game.lives,
      multiplier: game.multiplier,
      effects: _effects(),
      kmh: game.kmh,
      canBoost: game.canBoost,
      stageIdx: game.stageIdx,
      junctions: game.passed - game.first,
      showHint: game.time < 9 && game.delivered == 0,
    );
    if (next != state) {
      emit(next);
    }
    if (_overAt >= 0 && wallClock - _overAt > 1.1) {
      _overAt = -2;
      _finish();
    }
  }

  // Every timed gift that runs now, in a fixed order. One soft tick when the time left passes 2 s and 1 s.
  List<EffectTimer> _effects() {
    final ExtraCar? ex = game.extra;
    final bool carOn = ex != null && !ex.leaving && ex.delivering == null;
    final List<(GiftKind, double?, double)> all = [
      (GiftKind.rocket, game.rocket ? game.rocketLeft : null, game.cfg.rocketDuration),
      (GiftKind.shield, game.shield ? game.shieldLeft : null, game.cfg.shieldDuration),
      (GiftKind.slow, game.slow ? game.slowLeft : null, game.cfg.slowDuration),
      (GiftKind.magnet, game.magnet ? game.magnetLeft : null, game.cfg.magnetDuration),
      (GiftKind.car, carOn ? math.max(0.0, ex.until - game.time) : null, game.cfg.carDuration),
    ];
    final List<EffectTimer> out = [];
    for (final (GiftKind kind, double? left, double total) in all) {
      final double? prev = _fxLeft[kind];
      if (left != null && prev != null && left > 0 && left.ceil() < prev.ceil() && left.ceil() <= endingSeconds) {
        _sounds.play(GameSound.tick);
      }
      if (left == null) {
        _fxLeft.remove(kind);
        continue;
      }
      _fxLeft[kind] = left;
      out.add(EffectTimer(kind, _left(left, total), ending: left <= endingSeconds));
    }
    return out;
  }

  /// A tap on the speedometer.
  void boost() {
    if (!state.paused && !state.over) {
      game.boostTap();
    }
  }

  // Time left as 0..1 in steps of 1/20, so the HUD rebuilds only now and then.
  double _left(double left, double total) => left <= 0 ? 0 : (left / total * 20).ceil() / 20;

  @override
  Future<void> close() {
    _sounds.music(on: false);
    return super.close();
  }

  Future<void> _finish() async {
    final bool record = (await _scores.submit(GameMode.ride, game.score)).getOrElse((_) => false);
    // Sent now, or kept and sent when the internet is back; the game never waits for it.
    _leaderboard.submit(score: game.score, topKmh: game.maxKmh);
    emit(
      state.copyWith(
        over: true,
        loss: game.lastLoss,
        isRecord: record,
        best: _scores.best(GameMode.ride),
        maxKmh: game.maxKmh,
      ),
    );
  }
}
