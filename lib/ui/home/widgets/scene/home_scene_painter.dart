import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/scene/air_paint.dart';
import '/ui/shared/widgets/painting/scene/ground_paint.dart';
import '/ui/shared/widgets/painting/scene/light_paint.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/scene/sky_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/decor/roof_cover.dart';
import '/ui/shared/widgets/painting/side/loco_side_paint.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The picture of [HomeScene]: the scene of the ride without junctions.
class HomeScenePainter extends CustomPainter {
  HomeScenePainter({
    required this.time,
    required this.colors,
    required this.loco,
    required this.world,
    required this.rail,
  }) : super(repaint: time);

  final ValueListenable<double> time;
  final ArtPalette colors;
  final Locomotive loco;
  final World world;
  final double rail;

  static const List<TrainColor> _cars = [TrainColor.red, TrainColor.yellow, TrainColor.blue];

  /// How fast the train rolls (units a second), and how long one day lasts (seconds).
  static const double _speed = 48;
  static const double _day = 64;

  /// Painted this far past the stage: behind the status bar and on wide screens.
  static const double _overscan = 240;

  @override
  void paint(Canvas canvas, Size size) {
    final double t = time.value;
    final double down = rail - SceneFrame.rail;
    final Rect view = Rect.fromLTRB(
      size.width / 2 - 260 - (size.width > 400 ? size.width / 2 : 0),
      -80 - down,
      size.width / 2 + 260 + (size.width > 400 ? size.width / 2 : 0),
      size.height - down + 80,
    );
    final double head = size.width / 2 + 72;
    final double rolled = 2000 + t * _speed;
    final SceneFrame f = SceneFrame(
      colors: colors,
      view: view,
      camera: rolled - head,
      lift: 0,
      tilt: 0,
      world: world,
      // it opens at sunrise
      light: 0.5 + 0.5 * math.sin(t / _day * math.pi * 2),
      time: t,
    );
    canvas
      ..save()
      ..clipRect((Offset.zero & size).inflate(_overscan))
      ..translate(0, down);
    paintSky(canvas, f);
    paintHills(canvas, f);
    paintGround(canvas, f);
    TrackArt.straight(canvas, colors, view.left - 10, view.right + 10, SceneFrame.rail);
    final List<Offset> train = [
      Offset(head, SceneFrame.rail),
      for (int i = 0; i < _cars.length; i++) Offset(head - 44 - i * 44, SceneFrame.rail),
    ];
    paintDarkness(canvas, f, trainSpots(f, train, 0));
    paintWindows(canvas, f, 0.7);
    final RoofCover? cover = RoofCover.of(world);
    final double night = f.night;
    for (int i = train.length - 1; i >= 0; i--) {
      final double bob = math.sin(t * 7 + i) * 0.35;
      canvas
        ..save()
        ..translate(train[i].dx, train[i].dy);
      if (i < train.length - 1) {
        paintCoupling(
          canvas,
          colors,
          const Offset(-couplerReach, -couplerHeight),
          const Offset(couplerReach - 44, -couplerHeight),
        );
      }
      if (i == 0) {
        canvas
          ..save()
          ..translate(trainLampShift.dx, trainLampShift.dy);
        paintBeam(canvas, colors, (1.15 - f.light).clamp(0.0, 1.0));
        canvas.restore();
        paintTrainLoco(canvas, colors, loco, x: rolled, bob: bob, cover: cover);
      } else {
        paintSideCar(canvas, colors, _cars[i - 1], x: rolled, bob: bob, cover: cover, night: night);
      }
      canvas.restore();
    }
    paintWeather(canvas, f, t);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HomeScenePainter old) =>
      old.loco != loco || old.rail != rail || old.world != world || old.colors != colors;
}
