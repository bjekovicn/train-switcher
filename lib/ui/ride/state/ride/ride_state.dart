import 'package:equatable/equatable.dart';

import '/app/common/domain/game_banner.dart';
import '/app/ride/domain/ride_event.dart';

/// What the HUD and the overlays show. The track itself is drawn straight from the simulation.
class RideState extends Equatable {
  const RideState({
    this.score = 0,
    this.lives = 3,
    this.maxLives = 3,
    this.multiplier = 1,
    this.stageIdx = 0,
    this.junctions = 0,
    this.banner,
    this.bannerId = 0,
    this.paused = false,
    this.over = false,
    this.loss,
    this.best = 0,
    this.isRecord = false,
    this.showHint = true,
    this.effects = const [],
    this.kmh = 0,
    this.canBoost = false,
    this.boosts = 0,
    this.maxKmh = 0,
  });

  final int score;
  final int lives;
  final int maxLives;
  final int multiplier;
  final int stageIdx;
  final int junctions;
  final GameBanner? banner;
  final int bannerId;
  final bool paused;
  final bool over;
  final RideLoss? loss;
  final int best;
  final bool isRecord;
  final bool showHint;

  /// Timed gifts running now, in a fixed order (rocket, shield, slow motion, magnet, extra car).
  final List<EffectTimer> effects;

  /// Speedometer: km/h now, whether a tap still adds speed, taps so far, top speed of the game.
  final int kmh;
  final bool canBoost;
  final int boosts;
  final int maxKmh;

  RideState copyWith({
    int? score,
    int? lives,
    int? multiplier,
    int? stageIdx,
    int? junctions,
    GameBanner? banner,
    int? bannerId,
    bool? paused,
    bool? over,
    RideLoss? loss,
    int? best,
    bool? isRecord,
    bool? showHint,
    List<EffectTimer>? effects,
    int? kmh,
    bool? canBoost,
    int? boosts,
    int? maxKmh,
  }) => RideState(
    score: score ?? this.score,
    lives: lives ?? this.lives,
    maxLives: maxLives,
    multiplier: multiplier ?? this.multiplier,
    stageIdx: stageIdx ?? this.stageIdx,
    junctions: junctions ?? this.junctions,
    banner: banner ?? this.banner,
    bannerId: bannerId ?? this.bannerId,
    paused: paused ?? this.paused,
    over: over ?? this.over,
    loss: loss ?? this.loss,
    best: best ?? this.best,
    isRecord: isRecord ?? this.isRecord,
    showHint: showHint ?? this.showHint,
    effects: effects ?? this.effects,
    kmh: kmh ?? this.kmh,
    canBoost: canBoost ?? this.canBoost,
    boosts: boosts ?? this.boosts,
    maxKmh: maxKmh ?? this.maxKmh,
  );

  @override
  List<Object?> get props => [
    score,
    lives,
    maxLives,
    multiplier,
    stageIdx,
    junctions,
    banner,
    bannerId,
    effects,
    kmh,
    canBoost,
    boosts,
    maxKmh,
    paused,
    over,
    loss,
    best,
    isRecord,
    showHint,
  ];
}

/// One timed gift on the HUD: how much of its time is left, and whether it is about to end.
class EffectTimer extends Equatable {
  const EffectTimer(this.kind, this.left, {this.ending = false});

  final GiftKind kind;

  /// 0..1, in steps of 1/20 so the HUD rebuilds only now and then. A rocket stays at 0 until the next split.
  final double left;

  /// The last [RideCubit.endingSeconds] s: the chip blinks.
  final bool ending;

  @override
  List<Object?> get props => [kind, left, ending];
}
