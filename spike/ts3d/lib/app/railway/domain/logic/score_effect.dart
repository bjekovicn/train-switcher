import 'package:ts3d_probe/app/railway/domain/entities/train_color.dart';

enum ScoreEffectKind { points, miss, poof, extraLife, trap, shieldSaved, extraCar, carLeft }

/// A short-lived effect drawn on the track (floating points, a puff after a mistake).
class ScoreEffect {
  const ScoreEffect({
    required this.kind,
    required this.x,
    required this.y,
    required this.time,
    this.points = 0,
    this.color,
    this.angle = 0,
  });

  final ScoreEffectKind kind;
  final double x;
  final double y;
  final double time;
  final int points;
  final TrainColor? color;

  /// Heading of an uncoupled car.
  final double angle;
}
