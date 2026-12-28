import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show CustomPainter;

import '/app/railway/domain/entities/train_color.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/shared/widgets/painting/board/board_car_paint.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// A small train from above on the leg to stop [at], and the glow round that stop. [roll] 0 is the stop before.
class MapTrainPainter extends CustomPainter {
  MapTrainPainter({required this.colors, required this.at, required this.roll, required this.pulse})
    : super(repaint: Listenable.merge([roll, pulse]));

  final ArtPalette colors;
  final int at;
  final Animation<double> roll;
  final Animation<double> pulse;

  static const List<(TrainColor, BoardCar)> _cars = [
    (TrainColor.red, BoardCar.loco),
    (TrainColor.yellow, BoardCar.passenger),
    (TrainColor.blue, BoardCar.passenger),
  ];
  static const double _spacing = 25;

  /// How far before the middle of the stop the locomotive waits.
  static const double _gap = 48;

  late final PathMetric _line = _pathTo(at);

  static PathMetric _pathTo(int at) {
    final Path path = Path();
    // two legs, so that the cars have a track under them when the train starts
    for (int i = math.max(0, at - 1); i <= at; i++) {
      for (final Offset p in MapLayout.legs[i]) {
        path.getBounds().isEmpty && i == math.max(0, at - 1) && p == MapLayout.legs[i].first
            ? path.moveTo(p.dx, p.dy)
            : path.lineTo(p.dx, p.dy);
      }
    }
    return path.computeMetrics().first;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset stop = MapLayout.stops[at];
    paintGlow(
      canvas,
      colors,
      stop.dx,
      stop.dy,
      58 + pulse.value * 12,
      colors.scene.goldGlow,
      0.75 + pulse.value * 0.25,
    );
    // it comes out from behind the mountains (or the first station)
    canvas
      ..save()
      ..clipRect(const Rect.fromLTRB(-20, 0, MapLayout.width + 20, MapLayout.height - 40));
    final double end = _line.length - _gap;
    double leg = 0;
    final List<Offset> last = MapLayout.legs[at];
    for (int i = 1; i < last.length; i++) {
      leg += (last[i] - last[i - 1]).distance;
    }
    final double head = end - (leg - _gap / 2) * (1 - Curves.easeInOutCubic.transform(roll.value));
    for (int i = _cars.length - 1; i >= 0; i--) {
      final double s = head - i * _spacing;
      if (s < 0) {
        continue;
      }
      final Tangent t = _line.getTangentForOffset(s)!;
      canvas
        ..save()
        ..translate(t.position.dx, t.position.dy)
        ..rotate(-t.angle);
      paintBoardCar(canvas, colors, _cars[i].$1, _cars[i].$2);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MapTrainPainter old) => old.at != at || old.colors != colors;
}
