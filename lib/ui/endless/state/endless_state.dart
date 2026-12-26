import 'package:equatable/equatable.dart';

import '/app/endless/domain/events/endless_event.dart';
import '/app/railway/domain/entities/game_banner.dart';

/// What the HUD and the overlays show. The track itself is drawn straight from the simulation.
class EndlessState extends Equatable {
  const EndlessState({
    this.score = 0,
    this.lives = 3,
    this.maxLives = 3,
    this.multiplier = 1,
    this.stageIdx = 0,
    this.delivered = 0,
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
  final int delivered;
  final GameBanner? banner;

  /// Changes every time a banner should pop up (also when the same text comes again).
  final int bannerId;
  final bool paused;
  final bool over;
  final EndlessLoss? loss;
  final int best;
  final bool isRecord;
  final bool showHint;

  EndlessState copyWith({
    int? score,
    int? lives,
    int? maxLives,
    int? multiplier,
    int? stageIdx,
    int? delivered,
    GameBanner? banner,
    int? bannerId,
    bool? paused,
    bool? over,
    EndlessLoss? loss,
    int? best,
    bool? isRecord,
    bool? showHint,
  }) => EndlessState(
    score: score ?? this.score,
    lives: lives ?? this.lives,
    maxLives: maxLives ?? this.maxLives,
    multiplier: multiplier ?? this.multiplier,
    stageIdx: stageIdx ?? this.stageIdx,
    delivered: delivered ?? this.delivered,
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
    delivered,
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
