import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/track_map.dart';
import '/app/junction/domain/junction_game.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';

/// A swap level: the stations about to change blink, joined by dashed arcs while the change is announced.
class SwapPainter extends CustomPainter {
  SwapPainter({required this.game, required this.colors, required super.repaint});

  final JunctionGame Function() game;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final JunctionGame g = game();
    final List<String>? blink = g.blinking;
    if (blink == null) {
      return;
    }
    final double k = 0.5 + 0.5 * math.sin(g.sim.time * 10);
    final Color c = colors.accent.withValues(alpha: 0.35 + 0.6 * k);
    for (final String id in blink) {
      final TrackNode n = g.sim.map.nodes[id]!;
      canvas.drawCircle(Offset(n.x, n.y), 30 + 4 * k, PaintKit.stroke(c, 4, 1));
    }
    final StationChange? ch = g.change;
    if (g.phase != ChangePhase.announce || ch == null) {
      return;
    }
    // dashed arcs: "these two trade places", or "this colour spreads to those two"
    final List<(String, String)> arcs = ch.shuffle
        ? const []
        : ch.source == null
        ? [(ch.ids[0], ch.ids[1])]
        : [for (final String id in ch.ids) (ch.source!, id)];
    final Paint p = PaintKit.stroke(c, 3, 1);
    for (final (String from, String to) in arcs) {
      final TrackNode a = g.sim.map.nodes[from]!;
      final TrackNode b = g.sim.map.nodes[to]!;
      final Path arc = Path()
        ..moveTo(a.x + 34, a.y)
        ..quadraticBezierTo(math.min(705, math.max(a.x, b.x) + 60), (a.y + b.y) / 2, b.x + 34, b.y);
      for (final m in arc.computeMetrics()) {
        for (double d = 0; d < m.length; d += 15) {
          canvas.drawPath(m.extractPath(d, math.min(d + 8, m.length)), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(SwapPainter oldDelegate) => false;
}
