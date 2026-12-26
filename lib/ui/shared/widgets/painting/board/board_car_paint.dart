import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

enum BoardCar { loco, express, passenger, freight }

/// A car from above, 22 long: passenger cars with windows on the roof, freight cars open with their load. The canvas
/// is already on its middle and turned.
void paintBoardCar(Canvas canvas, ArtPalette c, TrainColor color, BoardCar kind, {double alpha = 1}) => SpriteCache
    .shared
    .get(('top', color, kind), 34, 26, resolution: 3.4, (canvas, _) {
      canvas.translate(17, 13);
      if (kind == BoardCar.loco || kind == BoardCar.express) {
        _engine(canvas, c, color, express: kind == BoardCar.express);
      } else {
        _wagon(canvas, c, color, freight: kind == BoardCar.freight);
      }
    })
    .paint(canvas, -17, -13, alpha: alpha, colors: c);

void _engine(Canvas canvas, ArtPalette c, TrainColor color, {required bool express}) {
  final Path body = express
      ? (Path()
          ..moveTo(-11, -8.5)
          ..lineTo(2, -8.5)
          ..quadraticBezierTo(14, -7, 14, 0)
          ..quadraticBezierTo(14, 7, 2, 8.5)
          ..lineTo(-11, 8.5)
          ..close())
      : (Path()..addRRect(
          RRect.fromLTRBAndCorners(
            -11,
            -8.5,
            13,
            8.5,
            topLeft: const Radius.circular(3),
            bottomLeft: const Radius.circular(3),
            topRight: const Radius.circular(7),
            bottomRight: const Radius.circular(7),
          ),
        ));
  canvas
    ..inked(body, c.car(color), c.line(color))
    ..box(4.5, -6, 4, 12, c.loco.windowFrame, 2)
    ..box(-9, -2, 11, 4, color == TrainColor.white ? c.scene.pale : c.white, 2);
  for (final double y in const [-5.2, 5.2]) {
    canvas.disc(express ? 10.5 : 11.5, express ? y * 0.7 : y, 1.9, c.loco.lamp);
  }
}

void _wagon(Canvas canvas, ArtPalette c, TrainColor color, {required bool freight}) {
  final Color base = c.car(color);
  final Color light = c.lighter(base, color == TrainColor.black ? 0.24 : 0.42);
  final Color dark = switch (color) {
    TrainColor.white => c.scene.pale,
    TrainColor.black => c.scene.darkDoor,
    _ => c.darker(base, 0.45),
  };
  canvas.inked(roundedPath(-11, -8.5, 22, 17, 5), base, c.line(color));
  if (freight) {
    canvas
      ..box(-8, -5.5, 16, 11, dark, 2)
      ..disc(-3.5, -1.5, 2.9, light)
      ..disc(1.5, 1.7, 2.9, light)
      ..disc(4, -2, 2.9, light);
    return;
  }
  canvas.box(-8.5, -5.8, 17, 11.6, light, 3.5);
  for (final double y in const [-4.2, 2.2]) {
    for (final double x in const [-6.0, -1.0, 4.0]) {
      canvas.box(x, y, 2.6, 2, dark);
    }
  }
  canvas.box(-7, -0.7, 14, 1.4, dark);
}
