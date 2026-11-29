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
    paused,
    over,
    loss,
    best,
    isRecord,
    showHint,
  ];
}
