import '/app/common/domain/train_color.dart';

enum ScoreEffectKind { points, detour, miss, poof, extraLife, trap, shieldSaved }

/// A short-lived effect drawn on the track (floating points, a puff after a mistake).
class ScoreEffect {
  const ScoreEffect({
    required this.kind,
    required this.x,
    required this.y,
    required this.time,
    this.points = 0,
    this.color,
  });

  final ScoreEffectKind kind;
  final double x;
  final double y;
  final double time;
  final int points;
  final TrainColor? color;
}
