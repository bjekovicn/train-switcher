import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/ride/widgets/scene/river_paint.dart';
import '/ui/shared/widgets/painting/board/board_switch_paint.dart';
import '/ui/shared/widgets/painting/gift_icon_paint.dart';
import '/ui/shared/widgets/painting/scene/scene_frame.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/track_art.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The junctions of the ride: stations, passengers, the chosen track in gold, gifts, closed tracks, switches and signs.
/// The canvas is on the ground (moved by the frame's lift).
class JunctionPaint {
  JunctionPaint(this.canvas, this.f, this.game, this.scene);

  final Canvas canvas;
  final SceneFrame f;
  final RideGame game;
  final RideScene scene;

  ArtPalette get c => f.colors;

  void paint() {
    final Junction? active = game.active;
    final (double, double)? tunnel = scene.tunnel;
    final List<Junction> seen = [
      for (final Junction j in game.junctions)
        if (j.split - j.signLead - 60 < f.to && j.join > f.from - 30 && (tunnel == null || j.split <= tunnel.$2)) j,
    ];
    for (final Junction j in seen) {
      _stations(j);
      if (game.rocket && j.locked == null) {
        for (int a = 0; a < j.arms; a++) {
          _gold(_lane(j, a), 0.8);
        }
      }
      if (j.locked != null || j == active) {
        _gold(_lane(j, j.current));
      }
    }
    if (active != null && tunnel == null) {
      final double from = math.max(game.headX, game.junction(active.index - 1)?.join ?? 0);
      if (active.split > from) {
        _gold(
          Path()
            ..moveTo(f.x(from), SceneFrame.rail + 1)
            ..lineTo(f.x(active.split), SceneFrame.rail + 1),
        );
      }
    }
    for (final Junction j in seen) {
      _gift(j);
      _barrier(j);
      _switch(j);
      if (j.signT != null || tunnel == null) {
        _sign(j, j == active);
      }
    }
  }

  Path _lane(Junction j, int arm, [double inset = 0]) {
    final Path p = Path();
    final double from = j.split + inset;
    final double to = j.join - inset;
    p.moveTo(f.x(from), game.armY(j, arm, from) + 1);
    for (double x = from + 8; x < to; x += 8) {
      p.lineTo(f.x(x), game.armY(j, arm, x) + 1);
    }
    return p..lineTo(f.x(to), game.armY(j, arm, to) + 1);
  }

  void _gold(Path path, [double alpha = 1]) => canvas
    ..drawPath(path, pen(c.scene.goldGlow.withValues(alpha: 0.3 * alpha), 11))
    ..drawPath(path, pen(c.scene.gold.withValues(alpha: alpha), 4));

  void _stations(Junction j) {
    final double mid = f.x(j.split + j.length / 2);
    if (!f.sees(mid, 100)) {
      return;
    }
    for (int a = 0; a < j.arms; a++) {
      final TrainColor color = j.stations[a];
      final double y = SceneFrame.rail + j.offsets[a];
      final bool here = j.served && (j.cargo ?? j.locked) == a;
      final double pop = here ? math.max(0, 1 - (game.headX - j.split - j.length / 2) / game.speed * 2.4) : 0;
      paintGlow(canvas, c, mid, y - 28, 56, c.glow(color), 0.12 + 0.3 * (1 - f.light));
      TrackArt.station(
        c,
        color,
        snow: f.world == World.winter,
      ).paint(canvas, mid - 74, y - 54 - pop.clamp(0.0, 1.0) * 5, colors: c);
      if (here || j.pulledAt != null) {
        continue;
      }
      for (int i = 0; i < j.waiting[a]; i++) {
        canvas
          ..save()
          ..translate(mid + RideScene.spot(i), y - 3);
        paintPassenger(
          canvas,
          c,
          color,
          scale: 1.25,
          hop: math.sin(f.time * 6 + i * 2 + a),
          blink: (f.time * 0.7 + i * 0.37 + a * 0.21) % 1 > 0.93,
        );
        canvas.restore();
      }
    }
  }

  // The switch as it always was (Nick, 26.12.): a white disc with an arrow the way the train will go, and beside it a
  // small lever that swings with every tap.
  void _switch(Junction j) {
    final double x = f.x(j.split);
    if (!f.sees(x, 60) || j.arms < 2) {
      return;
    }
    final double side = scene.levers[j.index] ?? 0.5;
    final double at = side * (j.arms - 1);
    final int low = at.floor().clamp(0, j.arms - 2);
    final double offset = lerpDouble(j.offsets[low], j.offsets[low + 1], at - low)!;
    final double since = game.time - (scene.tapped[j.index] ?? -1);
    canvas
      ..save()
      ..translate(x, SceneFrame.rail)
      ..scale(0.74);
    paintBoardSwitch(
      canvas,
      c,
      Offset.zero,
      angle: math.atan(offset / 130),
      side: side,
      pulse: since < 0.3 ? 1 - since / 0.3 : 0,
      alpha: j.locked == null ? 1 : 0.55,
    );
    canvas.restore();
  }

  void _sign(Junction j, bool active) {
    const double w = RideGame.signWidth;
    final ({double x, double y, double height}) box = game.signBox(j);
    final double x = f.x(box.x);
    if (!f.sees(x + w / 2, w)) {
      return;
    }
    final double row = game.signRowHeight(j.arms);
    final double? since = j.signT;
    final double k = since == null ? 1 : 0.85 + 0.15 * ((game.time - since) * 5).clamp(0.0, 1.0);
    final bool all = game.rocket && j.locked == null;
    canvas
      ..save()
      ..translate(x + w / 2, box.y + box.height)
      ..scale(k)
      ..translate(-w / 2, -box.height)
      ..box(w / 2 - 4, box.height, 8, 56, c.ink)
      ..box(w / 2 - 2, box.height, 4, 55, c.scene.signPost)
      ..box(-4, -4, w + 8, box.height + 8, c.ink, 14)
      ..box(-2.5, -2.5, w + 5, box.height + 5, c.white, 13)
      ..box(0, 0, w, box.height, c.scene.signPanel, 11);
    for (int a = 0; a < j.arms; a++) {
      _signRow(j, a, 5 + row * (a + 0.5), row, all: all);
    }
    if (!active) {
      canvas.box(0, 0, w, box.height, c.scene.signPanel.withValues(alpha: 0.3), 11);
    }
    canvas.restore();
  }

  void _signRow(Junction j, int a, double y, double row, {required bool all}) {
    const double w = RideGame.signWidth;
    final TrainColor color = j.stations[a];
    final bool on = all || j.current == a;
    if (on) {
      canvas.box(3.5, y - row / 2 + 1, w - 7, row - 2, c.scene.gold, 8);
    }
    final double d = (a - (j.arms - 1) / 2) * 5.5 * 0.7;
    canvas.drawPath(
      Path()
        ..moveTo(10, y - d)
        ..cubicTo(17, y - d, 18, y + d, 26, y + d),
      pen(on ? c.ink : c.scene.signLine, 3),
    );
    final double r = row * 0.36;
    const double x = w - 17;
    paintGlow(canvas, c, x, y, r * 2.5, c.glow(color), 0.55);
    canvas
      ..inkedDisc(x, y, r, c.car(color), color == TrainColor.black ? c.white : c.ink, 1.7)
      ..drawOval(
        Rect.fromCenter(center: Offset(x - r * 0.3, y - r * 0.4), width: r * 0.76, height: r * 0.44),
        Paint()..color = c.white.withValues(alpha: 0.5),
      );
    if (all) {
      final Path tick = Path()
        ..moveTo(w - 22, y)
        ..lineTo(w - 18, y + 4)
        ..lineTo(w - 11, y - 5);
      canvas
        ..drawPath(tick, pen(c.ink, 5))
        ..drawPath(tick, pen(c.scene.correct, 2.6));
    } else if (j.revealed && j.closed == a) {
      final Path cross = Path()
        ..moveTo(w - 25, y - 7)
        ..lineTo(w - 9, y + 7)
        ..moveTo(w - 9, y - 7)
        ..lineTo(w - 25, y + 7);
      canvas
        ..drawPath(cross, pen(c.ink, 7))
        ..drawPath(cross, pen(c.scene.hurt, 4));
    }
  }

  void _gift(Junction j) {
    final Gift? g = j.gift;
    if (g == null || g.taken || !f.sees(f.x(g.x), 20)) {
      return;
    }
    final double x = f.x(g.x);
    final double y = game.armY(j, g.arm, g.x) - 19 + math.sin(f.time * 4) * 2.5;
    paintGlow(canvas, c, x, y, 34, c.scene.warm, 0.75);
    canvas
      ..save()
      ..translate(x, y)
      ..save()
      ..rotate(f.time * 0.8);
    final Path rays = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      Offset at(double side, double out) =>
          Offset(math.cos(a) * side + math.sin(a) * out, math.sin(a) * side - math.cos(a) * out);
      rays.addPolygon([at(-2.5, 15), at(0, 24), at(2.5, 15)], true);
    }
    canvas
      ..fillPath(rays, c.scene.warm.withValues(alpha: 0.55))
      ..restore()
      ..disc(0, 0, 16.5, c.ink)
      ..disc(0, 0, 15, c.scene.gold)
      ..disc(0, 0, 12.5, c.scene.giftDisc)
      ..scale(0.75);
    paintGiftIcon(canvas, c.app, g.kind);
    canvas.restore();
  }

  // Roadworks: a striped barricade with two warning lamps and a cone drops onto the track. A drawbridge opens
  // instead: its two leaves go up and a boat sails through. The track behind is dashed red.
  void _barrier(Junction j) {
    final int? arm = j.closed;
    if (!j.revealed || arm == null || j.hit) {
      return;
    }
    final double at = game.barrierX(j);
    final double x = f.x(at);
    final double y = game.armY(j, arm, at);
    final double age = game.time - (j.revealT ?? 0);
    final bool lit = math.sin(f.time * 12) > 0;
    final Path dashes = Path();
    for (final PathMetric m in _lane(j, arm, 60).computeMetrics()) {
      for (double d = 0; d < m.length; d += 12) {
        dashes.addPath(m.extractPath(d, d + 5), Offset.zero);
      }
    }
    canvas.drawPath(dashes, pen(c.scene.hurt.withValues(alpha: 0.75), 3, cap: StrokeCap.butt));
    if (!f.sees(x, 60)) {
      return;
    }
    if (j.drawbridge) {
      final RiverPaint river = RiverPaint(canvas, f, game.cfg.riverWidth);
      final bool low = y > SceneFrame.rail + 4;
      // the boat comes through the opening; under a track above the ground it sails out from under the line
      final double keel = (low ? y + 9 : RiverPaint.shore - 1) + math.min(age * 4, 6);
      final double open = (age / 0.6).clamp(0.0, 1.0);
      river
        ..boat(river.middle(x, keel), keel, scale: 0.6 + 0.4 * open)
        ..leaves(x, y, open, (sx) => game.armY(j, arm, sx + f.camera), lit: lit);
      return;
    }
    canvas
      ..save()
      ..translate(x, y);
    _barricade(age, lit);
    canvas.restore();
    paintGlow(canvas, c, x, y - 34, 34, c.scene.lamp, lit ? 0.9 : 0.35);
  }

  // It falls from above and lands with a small bounce.
  void _barricade(double age, bool lit) {
    final double fall = (age * 4.5).clamp(0.0, 1.0);
    final double bounce = age < 0.5 ? math.sin(((age - 0.22) * 11).clamp(0.0, math.pi)) * 3 : 0;
    canvas.translate(0, -(1 - fall * fall) * 70 - bounce);
    // the legs: two trestles
    for (final double side in const [-1, 1]) {
      canvas
        ..line(side * 13, -30, side * 18, 0, c.ink, 5.4)
        ..line(side * 13, -30, side * 9, 0, c.ink, 5.4)
        ..line(side * 13, -29, side * 17.6, -1, c.scene.leverRod, 2.4)
        ..line(side * 13, -29, side * 9.4, -1, c.scene.leverRod, 2.4);
    }
    for (final (double top, double height) in const [(-30.0, 10.0), (-16.0, 8.0)]) {
      final Path board = roundedPath(-21, top, 42, height, 2.5);
      canvas
        ..inked(board, c.white, c.ink, 1.8)
        ..save()
        ..clipPath(board);
      for (int i = -4; i < 5; i++) {
        final double s = i * 11.0;
        canvas.fillPath(
          polygon([(s, top + height), (s + 5.5, top + height), (s + 11, top), (s + 5.5, top)]),
          c.scene.hurt,
        );
      }
      canvas.restore();
    }
    for (final double side in const [-1, 1]) {
      final bool on = lit == (side < 0);
      canvas
        ..box(side * 15 - 2, -34, 4, 5, c.ink)
        ..inkedDisc(side * 15, -37, 4.4, on ? c.scene.sun : c.scene.lamp.withValues(alpha: 0.55), c.ink, 1.5);
      if (on) {
        canvas.disc(side * 15 - 1.2, -38.2, 1.3, c.white);
      }
    }
    final Path cone = polygon(const [(-33, -2), (-25, -2), (-27.6, -16), (-30.4, -16)]);
    canvas
      ..inked(cone, c.car(TrainColor.orange), c.ink, 1.6)
      ..save()
      ..clipPath(cone)
      ..box(-34, -11, 10, 3.4, c.white)
      ..restore()
      ..inked(roundedPath(-36, -3, 14, 4, 1.5), c.car(TrainColor.orange), c.ink, 1.6);
  }

  /// The lamps in the cave of every junction on the screen: (screen x, height, the junction's own light).
  static List<Offset> caveLamps(SceneFrame f, RideGame game) => [
    for (final Junction j in game.junctions)
      if (j.split < f.to + 20 && j.join > f.from)
        for (final Offset l in sprite(f, game, j).marks.lamps)
          // no lamp hangs over the river of a drawbridge
          if (!j.drawbridge || (l.dx - game.cfg.drawbridgeAt).abs() > 50)
            Offset(f.x(j.split + l.dx), SceneFrame.rail + l.dy),
  ];

  static Sprite sprite(SceneFrame f, RideGame game, Junction j) =>
      TrackArt.junction(f.colors, f.world, offsets: j.offsets, length: j.length, shape: game.armShape);
}
