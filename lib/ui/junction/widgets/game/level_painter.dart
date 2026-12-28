import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/junction/domain/logic/junction_game.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// What a level's twists put on the switches and stations: the wind and the frost that come to a switch, the ice on a
/// frozen one, and at every station how many of its trains have come. Over the night, so it is always seen.
class LevelPainter extends CustomPainter {
  LevelPainter({
    required this.game,
    required this.colors,
    required this.clock,
    required this.broken,
    required super.repaint,
  });

  final JunctionGame Function() game;
  final ArtPalette colors;
  final double Function() clock;

  /// When the ice on each switch was broken (wall clock seconds).
  final Map<String, double> broken;

  @override
  void paint(Canvas canvas, Size size) {
    final JunctionGame g = game();
    final Map<String, TrackNode> nodes = g.sim.map.nodes;
    for (final String id in g.sim.frozen) {
      _ice(canvas, nodes[id]!, 1);
    }
    if (g.threatened case final String id) {
      g.frost ? _ice(canvas, nodes[id]!, g.threat) : _wind(canvas, nodes[id]!, g.threat);
    }
    broken.forEach((id, at) {
      final double k = (clock() - at) / 0.5;
      if (k < 1) {
        _shards(canvas, nodes[id]!, k);
      }
    });
    if (g.level.has(JunctionTwist.everyStation)) {
      for (final TrackNode n in nodes.values) {
        if (n.type == NodeType.station) {
          _count(canvas, g, n);
        }
      }
    }
  }

  // Ice grows over the switch ([k] 0 to 1); when it is whole, the switch is frozen.
  void _ice(Canvas canvas, TrackNode n, double k) {
    canvas
      ..save()
      ..translate(n.x, n.y);
    final Path block = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4 + 0.3;
      final double r = (i.isEven ? 25 : 21) * (0.55 + 0.45 * k);
      i == 0 ? block.moveTo(math.cos(a) * r, math.sin(a) * r) : block.lineTo(math.cos(a) * r, math.sin(a) * r);
    }
    block.close();
    canvas
      ..drawPath(block, pen(colors.ink.withValues(alpha: 0.7 * k), 5))
      ..drawPath(block, Paint()..color = colors.scene.ice.withValues(alpha: 0.62 * k))
      ..drawPath(block, pen(colors.white.withValues(alpha: k), 2.4))
      ..line(-11, -4, -3, -13, colors.white.withValues(alpha: k), 3)
      ..line(-7, 4, 1, -5, colors.white.withValues(alpha: 0.7 * k), 2.2)
      ..restore();
  }

  void _shards(Canvas canvas, TrackNode n, double k) {
    for (int i = 0; i < 9; i++) {
      final double a = i * math.pi * 2 / 9 + noise(i);
      final double r = 14 + 34 * k * (0.7 + noise(i + 0.5) * 0.5);
      canvas
        ..save()
        ..translate(n.x + math.cos(a) * r, n.y + math.sin(a) * r + 14 * k * k)
        ..rotate(a + k * 4)
        ..fillPath(polygon(const [(-5, 3), (0, -6), (5, 2)]), colors.scene.ice.withValues(alpha: 1 - k))
        ..restore();
    }
  }

  // Gusts sweep round the switch, faster and faster, before it turns.
  void _wind(Canvas canvas, TrackNode n, double k) {
    canvas
      ..save()
      ..translate(n.x, n.y)
      ..rotate(clock() * (3 + 6 * k));
    for (int i = 0; i < 3; i++) {
      final Path gust = Path();
      for (int s = 0; s <= 10; s++) {
        final double a = i * math.pi * 2 / 3 + s * 0.16;
        final double r = 20 + s * 1.3;
        s == 0 ? gust.moveTo(math.cos(a) * r, math.sin(a) * r) : gust.lineTo(math.cos(a) * r, math.sin(a) * r);
      }
      canvas
        ..drawPath(gust, pen(colors.ink, 7))
        ..drawPath(gust, pen(colors.scene.gold, 3.8));
    }
    canvas.restore();
  }

  void _count(Canvas canvas, JunctionGame g, TrackNode n) {
    final int each = g.level.each;
    final int have = math.min(each, g.perStation[n.color!] ?? 0);
    final double scale = g.sim.map.def.stationScale;
    final double x = n.x + 26 * scale + 34 * scale;
    if (have == each) {
      canvas
        ..inkedDisc(x, n.y, 8, colors.scene.correct, colors.ink, 2)
        ..drawPath(
          Path()
            ..moveTo(x - 3.8, n.y + 0.2)
            ..lineTo(x - 1, n.y + 3.2)
            ..lineTo(x + 4, n.y - 3),
          pen(colors.ink, 2.4),
        );
      return;
    }
    for (int i = 0; i < each; i++) {
      final double y = n.y + (i - (each - 1) / 2) * 12;
      canvas.inkedDisc(x, y, 3.8, i < have ? colors.scene.gold : colors.scene.signPanel, colors.white, 1.4);
    }
  }

  @override
  bool shouldRepaint(LevelPainter oldDelegate) => false;
}
