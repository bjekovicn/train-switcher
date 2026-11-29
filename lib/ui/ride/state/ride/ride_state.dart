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
    this.rocket = 0,
    this.shield = 0,
    this.slow = 0,
    this.magnet = 0,
    this.car = 0,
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

  /// Rocket time left, 0..1 (0 = no rocket).
  final double rocket;

  /// Shield, slow motion and magnet time left, 0..1 (0 = off).
  final double shield;
  final double slow;
  final double magnet;

  /// Extra car time left, 0..1 (0 = none or leaving).
  final double car;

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
    double? rocket,
    double? shield,
    double? slow,
    double? magnet,
    double? car,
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
    rocket: rocket ?? this.rocket,
    shield: shield ?? this.shield,
    slow: slow ?? this.slow,
    magnet: magnet ?? this.magnet,
    car: car ?? this.car,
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
    rocket,
    shield,
    slow,
    magnet,
    car,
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
