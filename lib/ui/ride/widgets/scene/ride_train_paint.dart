import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/logic/vec.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/shared/widgets/painting/gift_icon_paint.dart';
import '/ui/shared/widgets/painting/scene/light_paint.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/loco_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// The player's train with what its gifts do to it: the fire of a rocket, the trail of slow motion, the bubble of a
/// shield, the waves of a magnet. The canvas is on the ground.
class RideTrainPaint {
  const RideTrainPaint(this.canvas, this.f, this.game, this.scene, this.loco);

  final Canvas canvas;
  final SceneFrame f;
  final RideGame game;
  final RideScene scene;
  final Locomotive loco;

  ArtPalette get c => f.colors;
  List<TrackPoint> get _cars => scene.cars;

  void paint() {
    if (scene.slow > 0.05) {
      for (int i = 3; i > 0; i--) {
        _bodies(ghost: 0.16 * scene.slow, back: i * 15.0);
      }
    }
    final TrackPoint head = _cars.first;
    _at(head, () => paintBeam(canvas, c, (1.15 - f.light).clamp(0.0, 1.0) + scene.dark));
    if (scene.rocket > 0.03) {
      _at(head, () => _fire(0));
      _at(_cars.last, () => _fire(1));
    }
    _bodies();
    if (game.shield) {
      _shield();
    }
    if (game.magnet) {
      _at(head, _magnet);
    }
  }

  void _at(TrackPoint p, void Function() draw) {
    canvas
      ..save()
      ..translate(f.x(p.x), p.y)
      ..rotate(p.angle);
    draw();
    canvas.restore();
  }

  // Where the coupler of the vehicle at [p] is on the screen: [side] 1 at its front, -1 at its back.
  Offset _coupler(TrackPoint p, double side) {
    final double cos = math.cos(p.angle);
    final double sin = math.sin(p.angle);
    return Offset(
      f.x(p.x) + side * couplerReach * cos + couplerHeight * sin,
      p.y + side * couplerReach * sin - couplerHeight * cos,
    );
  }

  void _bodies({double? ghost, double back = 0}) {
    final int last = _cars.length - 1;
    if (ghost == null) {
      for (int i = 0; i < last; i++) {
        paintCoupling(canvas, c, _coupler(_cars[i], -1), _coupler(_cars[i + 1], 1));
      }
    }
    for (int i = last; i >= 0; i--) {
      final TrackPoint p = _cars[i];
      canvas
        ..save()
        ..translate(f.x(p.x - back), back == 0 ? p.y : game.pathY(p.x - back))
        ..rotate(p.angle);
      final double bob = math.sin(p.x * 0.09 + i) * 0.35;
      if (i == 0) {
        paintSideLoco(canvas, c, loco, x: p.x, bob: bob, ghost: ghost);
      } else {
        paintSideCar(canvas, c, game.cars[i - 1], x: p.x, bob: bob, alpha: ghost ?? 1);
        if (ghost == null && i == last && game.extra?.color == game.cars[i - 1]) {
          canvas
            ..translate(0, -36)
            ..scale(0.55);
          paintGiftIcon(canvas, c.app, GiftKind.car);
        }
      }
      canvas.restore();
    }
  }

  void _fire(int i) {
    final double k = scene.rocket * (0.8 + 0.3 * math.sin(f.time * 60 + i));
    paintGlow(canvas, c, -34, -14, 40, c.scene.fire, scene.rocket, add: true);
    for (final (Color color, double length, double half) in [
      (c.scene.fire, 58.0, 10.0),
      (c.scene.gold, 40.0, 7.0),
      (c.white, 22.0, 4.0),
    ]) {
      canvas.fillPath(
        Path()
          ..moveTo(-20, -14 - half)
          ..quadraticBezierTo(-24 - length * k, -14, -20, -14 + half)
          ..close(),
        color,
      );
    }
  }

  // One bubble round the whole train; it follows the track and blinks before it ends.
  void _shield() {
    final double end = (game.shieldLeft / 1.5).clamp(0.0, 1.0);
    final double k = end < 1 && math.sin(f.time * 22) > 0.2 ? 0.45 : 1;
    final double from = _cars.last.x - 12;
    final double to = _cars.first.x + 18;
    Path along(double dy) {
      final Path p = Path()..moveTo(f.x(from), game.pathY(from) - 16 + dy);
      for (double x = from + 8; x < to; x += 8) {
        p.lineTo(f.x(x), game.pathY(x) - 16 + dy);
      }
      return p..lineTo(f.x(to), game.pathY(to) - 16 + dy);
    }

    final Color rim = c.scene.shieldRim.withValues(alpha: 0.9 * k);
    canvas
      ..drawPath(along(0), pen(c.scene.shieldGlow.withValues(alpha: 0.24 * k), 51))
      ..drawPath(along(-25), pen(rim, 2.6))
      ..drawPath(along(25), pen(rim, 2));
    for (final (TrackPoint p, double x, double side) in [(_cars.first, to, 1.0), (_cars.last, from, -1.0)]) {
      canvas
        ..save()
        ..translate(f.x(x), game.pathY(x) - 16)
        ..rotate(p.angle)
        ..drawArc(Rect.fromCircle(center: Offset.zero, radius: 25), -math.pi / 2, math.pi * side, false, pen(rim, 2.4))
        ..restore();
    }
    final double shine = (f.time * 0.7) % 1.6;
    if (shine < 1) {
      final double x = from + (to - from) * shine;
      canvas
        ..save()
        ..translate(f.x(x), game.pathY(x) - 16)
        ..rotate(0.4)
        ..box(-5, -23, 10, 46, c.white.withValues(alpha: 0.4))
        ..restore();
    }
  }

  void _magnet() {
    for (int i = 0; i < 3; i++) {
      final double u = (f.time * 1.6 + i / 3) % 1;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(20, -20), radius: 16 + u * 62),
        -1,
        2,
        false,
        pen(c.scene.magnetWave.withValues(alpha: 1 - u), 3),
      );
    }
    canvas
      ..translate(0, -50 + math.sin(f.time * 5) * 2)
      ..scale(0.85);
    paintGiftIcon(canvas, c.app, GiftKind.magnet);
  }
}
