import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// A plain little train (a locomotive and two cars as rounded blocks) running round an oval track, seen from above.
/// [t] is the lap, 0 to 1.
class TrackLoaderPainter extends CustomPainter {
  TrackLoaderPainter({
    required this.t,
    required this.rail,
    required this.sleeper,
    required this.loco,
    required this.cars,
    required this.window,
  });

  final double t;
  final Color rail;
  final Color sleeper;
  final Color loco;
  final List<Color> cars;
  final Color window;

  @override
  void paint(Canvas canvas, Size size) {
    final double gauge = size.height * 0.12;
    final Rect oval = Rect.fromLTRB(gauge * 1.6, gauge * 1.6, size.width - gauge * 1.6, size.height - gauge * 1.6);
    final RRect mid = RRect.fromRectAndRadius(oval, Radius.circular(oval.height / 2));
    final Path path = Path()..addRRect(mid);
    final PathMetric metric = path.computeMetrics().first;
    final double len = metric.length;

    // sleepers across the track, then the two rails
    final Paint sl = Paint()
      ..color = sleeper
      ..strokeWidth = gauge * 0.45
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < len; d += gauge * 1.1) {
      final Tangent? tg = metric.getTangentForOffset(d);
      if (tg == null) {
        continue;
      }
      final Offset n = Offset(-tg.vector.dy, tg.vector.dx) * gauge * 0.95;
      canvas.drawLine(tg.position - n, tg.position + n, sl);
    }
    final Paint rl = Paint()
      ..color = rail
      ..style = PaintingStyle.stroke
      ..strokeWidth = gauge * 0.22;
    canvas
      ..drawRRect(mid.inflate(gauge * 0.6), rl)
      ..drawRRect(mid.deflate(gauge * 0.6), rl);

    // the train: locomotive in front, the cars behind it
    final double block = gauge * 3.1;
    final double gap = gauge * 0.5;
    final double head = t * len;
    final List<Color> body = [loco, ...cars];
    for (int i = 0; i < body.length; i++) {
      final double d = (head - i * (block + gap) - block / 2) % len;
      final Tangent? tg = metric.getTangentForOffset(d);
      if (tg == null) {
        continue;
      }
      canvas
        ..save()
        ..translate(tg.position.dx, tg.position.dy)
        ..rotate(math.atan2(tg.vector.dy, tg.vector.dx));
      final Rect r = Rect.fromCenter(center: Offset.zero, width: block, height: gauge * 1.7);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          r,
          topLeft: Radius.circular(gauge * 0.4),
          bottomLeft: Radius.circular(gauge * 0.4),
          topRight: Radius.circular(gauge * (i == 0 ? 0.85 : 0.4)),
          bottomRight: Radius.circular(gauge * (i == 0 ? 0.85 : 0.4)),
        ),
        Paint()..color = body[i],
      );
      // the windscreen on the locomotive, a window strip on the cars
      canvas.drawRRect(
        i == 0
            ? RRect.fromRectAndRadius(
                Rect.fromLTWH(r.right - gauge * 1.0, r.top + gauge * 0.35, gauge * 0.45, r.height - gauge * 0.7),
                Radius.circular(gauge * 0.2),
              )
            : RRect.fromRectAndRadius(r.deflate(gauge * 0.5), Radius.circular(gauge * 0.2)),
        Paint()..color = window.withValues(alpha: i == 0 ? 0.9 : 0.35),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(TrackLoaderPainter old) => old.t != t;
}
