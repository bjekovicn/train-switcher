import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/logic/vec.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// Night ([amount] 1, or less while dusk falls or day breaks): the map goes dark, every train carries its own light (the loco a bigger one), and stations,
/// levers and the main tunnel glow a little, so a train's colour and its way are always visible.
class NightPainter extends CustomPainter {
  NightPainter({required this.game, required this.colors, required this.amount, required super.repaint});

  final EndlessGame game;

  /// How dark it is now, 0 (day) to 1.
  final double Function() amount;
  final ArtPalette colors;

  /// The dark also covers the screen past the stage edges (see GameStage), on phones wider or taller than the stage.
  static const double _overscan = 200;

  void _hole(Canvas canvas, double x, double y, double r) {
    canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = RadialGradient(
          colors: [colors.app.darkness, colors.app.darkness, colors.app.darkness.withValues(alpha: 0)],
          stops: const [0, 0.35, 1],
        ).createShader(Rect.fromCircle(center: Offset(x, y), radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double a = amount();
    if (a <= 0) {
      return;
    }
    final Rect all = (Offset.zero & size).inflate(_overscan);
    // one layer for the dark, its holes and its fading: a second one would cost a whole screen more every frame
    canvas.saveLayer(all, Paint()..color = colors.app.darkness.withValues(alpha: a));
    canvas.drawRect(all, Paint()..color = colors.app.darkness.withValues(alpha: 0.93));
    for (final TrackNode n in game.map.nodes.values) {
      switch (n.type) {
        case NodeType.station:
          _hole(canvas, n.x + 20, n.y - 3, 44);
        case NodeType.switchNode:
          _hole(canvas, n.x, n.y, 36);
          _hole(canvas, n.x - 30, n.y + 34, 22);
        case NodeType.tunnel:
          if (!n.rush) {
            _hole(canvas, n.x - 6, n.y, 46);
          }
        case NodeType.merge:
          break;
      }
    }
    for (final Train t in game.trains) {
      if (t.t0 > game.time) {
        continue;
      }
      final List<TrackPoint> cars = game.carPositions(t);
      for (int i = 0; i < cars.length; i++) {
        _hole(canvas, cars[i].x, cars[i].y, i == 0 ? 80 : 46);
      }
    }
    canvas.restore();
    for (final Train t in game.trains) {
      if (t.t0 > game.time) {
        continue;
      }
      final (int, TrackPoint)? first = game.carsOnTrack(t).firstOrNull;
      if (first != null && first.$1 == 0) {
        final TrackPoint p = first.$2;
        final double x = p.x + 17 * math.cos(p.angle);
        final double y = p.y + 17 * math.sin(p.angle);
        paintGlow(canvas, colors, x, y, 22, colors.scene.headlight, a * 0.8, add: true);
      }
    }
  }

  @override
  bool shouldRepaint(NightPainter oldDelegate) => false;
}
