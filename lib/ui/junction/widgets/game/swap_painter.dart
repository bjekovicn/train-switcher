import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/logic/track_map.dart';
import '/app/junction/domain/logic/junction_game.dart';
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
    final double scale = g.sim.map.def.stationScale;
    // the hall is drawn right of its node (see EndlessPainter): ring its centre
    Offset hall(TrackNode n) => Offset(n.x + 26 * scale, n.y - 4 * scale);
    for (final String id in blink) {
      final Offset at = hall(g.sim.map.nodes[id]!);
      final double r = (35 + 4 * k) * scale;
      canvas
        ..drawCircle(at, r, PaintKit.stroke(colors.ink, 8))
        ..drawCircle(at, r, PaintKit.stroke(colors.accent, 4.5));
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
      final Offset a = hall(g.sim.map.nodes[from]!) + Offset(38 * scale, 0);
      final Offset b = hall(g.sim.map.nodes[to]!) + Offset(38 * scale, 0);
      final Path arc = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(math.min(712, math.max(a.dx, b.dx) + 30 * scale), (a.dy + b.dy) / 2, b.dx, b.dy);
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
