import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/winter/winter_passenger_paint.dart';

enum ParticleKind {
  /// A round spark; [Particle.add] makes it glow.
  spark,

  /// A light of a firework.
  firework,

  /// A puff from the chimney.
  smoke,

  /// A passenger who jumps into car [Particle.car].
  boarding,

  /// A passenger who gets off.
  leaving,
}

/// A small moving thing of the ride scene, in world units.
class Particle {
  Particle(
    this.kind, {
    required this.x,
    required this.y,
    required this.life,
    this.vx = 0,
    this.vy = 0,
    this.gravity = 0,
    this.size = 2,
    this.wait = 0,
    this.color,
    this.passenger,
    this.hat,
    this.car = 0,
    this.add = false,
  });

  final ParticleKind kind;
  double x;
  double y;
  double vx;
  double vy;
  final double gravity;
  final double life;
  final double size;

  /// Seconds before it starts to move (a firework is not seen before).
  final double wait;
  final Color? color;
  final TrainColor? passenger;

  /// What the passenger wears on the head when it is winter.
  final WinterHat? hat;
  final int car;
  final bool add;
  double age = 0;

  /// 0..1 through its life.
  double get done => (age / life).clamp(0.0, 1.0);

  /// Moves it by one frame; false when it is over.
  bool move(double dt) {
    age += dt;
    if (age >= life) {
      return false;
    }
    if (age >= wait && kind != ParticleKind.boarding) {
      vy += gravity * dt;
      x += vx * dt;
      y += vy * dt;
    }
    return true;
  }
}
