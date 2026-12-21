import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/lever_paint.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/station_paint.dart';
import '/ui/shared/widgets/painting/train_paint.dart';

/// Draws the endless mode in world units (720 × 400), the same way as the prototype.
class EndlessPainter extends CustomPainter {
  EndlessPainter({
    required this.game,
    required this.colors,
    required this.scoreStyle,
    required this.clock,
    required this.flips,
    required super.repaint,
    this.neutralTunnels = false,
  });

  /// Junction (Nick 10.12.): the tunnel glows neutral before a train leaves, so its colour is seen only once it is out.
  final bool neutralTunnels;

  final EndlessGame game;
  final AppColors colors;
  final TextStyle scoreStyle;
  final double Function() clock;

  /// Read when the frame is painted, never stored: the painter outlives many frames.
  double get now => clock();

  /// When each lever was last flipped (wall clock seconds) and from which side, for its swing.
  final Map<String, (double, int)> flips;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, PaintKit.fill(colors.background));
    TrackMap map = game.map;
    final Map<String, double> nodeAlpha = {};
    final Map<String, double> edgeAlpha = {};
    if (game.mode == EndlessMode.morph && game.morphFrom != null) {
      final double t = game.morphT;
      final double e = t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
      map = _morph(game.morphFrom!, game.morphTo!, e, nodeAlpha, edgeAlpha);
    } else {
      for (final TrackNode n in map.nodes.values) {
        nodeAlpha[n.id] = n.type == NodeType.tunnel ? game.tunnelVisibility(n.id) : 1;
      }
      for (final TrackEdge e in map.edges.values) {
        edgeAlpha[e.id] = nodeAlpha[e.from]!;
      }
    }
    _track(canvas, map, edgeAlpha);
    final double scale = map.def.stationScale;
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.station) {
        paintStationHall(
          canvas,
          colors,
          Offset(n.x + 26 * scale, n.y - 10 * scale),
          colors.train(n.color!),
          scale,
          alpha: nodeAlpha[n.id] ?? 1,
        );
      }
    }
    for (final Train t in game.trains) {
      _train(canvas, t);
    }
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.tunnel) {
        _tunnel(canvas, n, nodeAlpha[n.id] ?? 1);
      }
    }
    for (final TrackNode n in map.nodes.values) {
      if (n.type != NodeType.switchNode) {
        continue;
      }
      final int state = game.switches[n.id] ?? 0;
      final TrackEdge? e = map.edges[n.outs[math.min(state, n.outs.length - 1)]];
      double ang = 0;
      if (e != null) {
        final TrackPoint p = e.pointAt(math.min(70, e.len * 0.5));
        ang = math.atan2(p.y - n.y, p.x - n.x);
      }
      if (game.mode == EndlessMode.morph) {
        paintSwitchDisc(canvas, colors, Offset(n.x, n.y), ang, 0, alpha: nodeAlpha[n.id] ?? 1);
        continue;
      }
      final (double, int)? f = flips[n.id];
      final double? age = f == null ? null : now - f.$1;
      final double pulse = age == null ? 0 : math.max(0, 1 - age / 0.35);
      paintLever(canvas, colors, Offset(n.x - 30, n.y + 34), leverAngle(state, 2, age, f?.$2));
      paintSwitchDisc(canvas, colors, Offset(n.x, n.y), ang, pulse);
    }
    _effects(canvas);
  }

  void _track(Canvas canvas, TrackMap map, Map<String, double> edgeAlpha) {
    final Paint sleeper = PaintKit.fill(colors.sleeper);
    for (final TrackEdge e in map.edges.values) {
      final double a = edgeAlpha[e.id] ?? 1;
      if (a <= 0) {
        continue;
      }
      sleeper.color = colors.sleeper.withValues(alpha: a);
      final List<Offset> pts = [for (final Vec v in e.pts) Offset(v.x, v.y)];
      PaintKit.sleepers(canvas, pts, sleeper, 9, 3.2, 11);
    }
    for (final bool pass in [false, true]) {
      for (final TrackEdge e in map.edges.values) {
        final TrackNode from = map.nodes[e.from]!;
        final bool on = from.type != NodeType.switchNode || from.outs[game.switches[from.id] ?? 0] == e.id;
        if (on != pass) {
          continue;
        }
        final double a = edgeAlpha[e.id] ?? 1;
        if (a <= 0) {
          continue;
        }
        PaintKit.rails(
          canvas,
          [for (final Vec v in e.pts) Offset(v.x, v.y)],
          on ? colors.rail : colors.railOff,
          4.5,
          2.4,
          a,
        );
      }
    }
  }

  void _tunnel(Canvas canvas, TrackNode n, double alpha) {
    if (alpha <= 0) {
      return;
    }
    Color? glow;
    if (game.expressWaiting(n.id)) {
      glow = (game.time * 7).floor().isOdd ? colors.text : null;
    } else if (game.mode == EndlessMode.play &&
        !game.holdSpawns &&
        game.next.tunnel == n.id &&
        game.nextSpawnAt - game.time < 1.4) {
      final NextTrain nx = game.next;
      glow = nx.type == TrainType.fast
          ? null
          : (neutralTunnels ? colors.text : (nx.rainbow ? colors.light : colors.train(nx.colors.first)));
    }
    canvas
      ..save()
      ..translate(n.x, n.y)
      ..rotate(-math.pi / 2);
    final Path p = Path()
      ..moveTo(-28, 6)
      ..lineTo(-28, -14)
      ..arcTo(const Rect.fromLTWH(-28, -42, 56, 56), math.pi, math.pi, false)
      ..lineTo(28, 6)
      ..close();
    if (glow != null) {
      canvas.drawPath(p, PaintKit.glow(glow.withValues(alpha: alpha), 9));
    }
    canvas
      ..drawPath(p, PaintKit.fill(colors.tunnel, alpha))
      ..drawPath(p, PaintKit.stroke(glow ?? colors.tunnelRim, 4, alpha))
      ..restore();
  }

  void _train(Canvas canvas, Train t) {
    final List<TrackPoint> pos = game.carPositions(t);
    final double blink = t.lost ? 0.45 + 0.55 * math.sin(game.time * 9).abs() : 1;
    final CarConfig c = game.cfg.car;
    paintCouplers(canvas, colors, pos, 3, blink);
    for (int i = 0; i < pos.length; i++) {
      final TrainColor col = t.colors[i % t.colors.length];
      final bool fast = t.type == TrainType.fast;
      final CarKind kind = i == 0
          ? (fast ? CarKind.fastLoco : CarKind.loco)
          : (t.type == TrainType.freight ? CarKind.freight : (fast ? CarKind.fastPassenger : CarKind.passenger));
      paintCar(canvas, colors, pos[i], colors.train(col), kind, length: c.length, width: c.width, alpha: blink);
    }
  }

  void _effects(Canvas canvas) {
    for (final ScoreEffect e in game.effects) {
      final double k = (game.time - e.time) / 1.2;
      if (e.kind == ScoreEffectKind.points) {
        paintFloatingText(
          canvas,
          colors,
          '+${e.points}',
          scoreStyle.copyWith(color: colors.train(e.color!)),
          Offset(e.x, e.y),
          k,
        );
      } else {
        paintPoof(canvas, Offset(e.x, e.y), colors.textMuted, k);
      }
    }
  }

  // Map change animation: shared nodes slide to their new place, old parts fade out, new ones in.
  TrackMap _morph(MapDef from, MapDef to, double t, Map<String, double> nodeAlpha, Map<String, double> edgeAlpha) {
    final Map<String, NodeDef> a = {for (final NodeDef n in from.nodes) n.id: n};
    final Map<String, NodeDef> b = {for (final NodeDef n in to.nodes) n.id: n};
    final List<NodeDef> nodes = [];
    for (final String id in {...a.keys, ...b.keys}) {
      final NodeDef? na = a[id];
      final NodeDef? nb = b[id];
      if (na != null && nb != null) {
        final NodeDef base = t < 0.5 ? na : nb;
        nodes.add(
          NodeDef(
            id,
            base.type,
            na.x + (nb.x - na.x) * t,
            na.y + (nb.y - na.y) * t,
            color: base.color,
            rush: base.rush,
          ),
        );
        nodeAlpha[id] = 1;
      } else if (na != null) {
        nodes.add(na);
        nodeAlpha[id] = 1 - t;
      } else {
        nodes.add(nb!);
        nodeAlpha[id] = t;
      }
      final NodeDef n = nodes.last;
      if (n.type == NodeType.tunnel && n.rush) {
        nodeAlpha[id] = nodeAlpha[id]! * game.tunnelVisibility(id);
      }
    }
    final Set<String> fe = {for (final (String x, String y) in from.edges) '$x>$y'};
    final Set<String> te = {for (final (String x, String y) in to.edges) '$x>$y'};
    final List<(String, String)> edges = [];
    for (final (String x, String y) e in [...from.edges, ...to.edges]) {
      final String k = '${e.$1}>${e.$2}';
      if (edgeAlpha.containsKey(k)) {
        continue;
      }
      edges.add(e);
      edgeAlpha[k] = fe.contains(k) && te.contains(k) ? 1 : (fe.contains(k) ? 1 - t : t);
      final NodeDef src = nodes.firstWhere((n) => n.id == e.$1);
      if (src.type == NodeType.tunnel && src.rush) {
        edgeAlpha[k] = edgeAlpha[k]! * game.tunnelVisibility(src.id);
      }
    }
    return TrackMap.build(
      MapDef(nodes: nodes, edges: edges, stationScale: from.stationScale + (to.stationScale - from.stationScale) * t),
      geometryOnly: true,
    );
  }

  @override
  bool shouldRepaint(covariant EndlessPainter oldDelegate) => true;
}
