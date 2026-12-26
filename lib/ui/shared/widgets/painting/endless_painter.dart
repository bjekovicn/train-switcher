import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/board/board_car_paint.dart';
import '/ui/shared/widgets/painting/board/board_place_paint.dart';
import '/ui/shared/widgets/painting/board/board_switch_paint.dart';
import '/ui/shared/widgets/painting/board/board_track_paint.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// Draws the endless map (Junction) in world units (720 × 400): a dark signal box board with tunnels on the left and
/// stations on the right.
class EndlessPainter extends CustomPainter {
  EndlessPainter({
    required this.game,
    required this.art,
    required this.scoreStyle,
    required this.clock,
    required this.flips,
    required super.repaint,
    this.world = World.spring,
    this.neutralTunnels = false,
  });

  /// Junction (Nick 10.12.): the tunnel glows neutral before a train leaves, so its colour is seen only once it is out.
  final bool neutralTunnels;

  final EndlessGame game;
  final ArtPalette art;
  final TextStyle scoreStyle;
  final double Function() clock;

  /// Tints the board.
  final World world;

  AppColors get colors => art.app;

  /// Read when the frame is painted, never stored: the painter outlives many frames.
  double get now => clock();

  /// When each lever was last flipped (wall clock seconds) and from which side, for its swing.
  final Map<String, (double, int)> flips;

  // The board with every track that is always there, recorded once for each map.
  static final Expando<(World, Size, Picture)> _boards = Expando();

  Picture _board(TrackMap map, Size size) {
    final (World, Size, Picture)? known = _boards[map];
    if (known != null && known.$1 == world && known.$2 == size) {
      return known.$3;
    }
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    paintBoard(canvas, art, world, size);
    paintTrackBeds(canvas, art, map.edges.values.where((e) => !map.nodes[e.from]!.rush));
    final Picture made = recorder.endRecording();
    _boards[map] = (world, size, made);
    return made;
  }

  @override
  void paint(Canvas canvas, Size size) {
    TrackMap map = game.map;
    final Map<String, double> nodeAlpha = {};
    final Map<String, double> edgeAlpha = {};
    if (game.mode == EndlessMode.morph && game.morphFrom != null) {
      final double t = game.morphT;
      final double e = t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
      map = _morph(game.morphFrom!, game.morphTo!, e, nodeAlpha, edgeAlpha);
      paintBoard(canvas, art, world, size);
      for (final TrackEdge e in map.edges.values) {
        paintTrackBeds(canvas, art, [e], alpha: edgeAlpha[e.id] ?? 1);
      }
    } else {
      for (final TrackNode n in map.nodes.values) {
        nodeAlpha[n.id] = n.type == NodeType.tunnel ? game.tunnelVisibility(n.id) : 1;
      }
      for (final TrackEdge e in map.edges.values) {
        edgeAlpha[e.id] = nodeAlpha[e.from]!;
      }
      canvas.drawPicture(_board(map, size));
      for (final TrackEdge e in map.edges.values) {
        if (map.nodes[e.from]!.rush && edgeAlpha[e.id]! > 0) {
          paintTrackBeds(canvas, art, [e], alpha: edgeAlpha[e.id]!);
        }
      }
    }
    for (final TrackEdge e in map.edges.values) {
      final TrackNode from = map.nodes[e.from]!;
      final double a = edgeAlpha[e.id] ?? 1;
      if (a > 0 && (from.type != NodeType.switchNode || from.outs[game.switches[from.id] ?? 0] == e.id)) {
        paintSetTrack(canvas, art, e, alpha: a);
      }
    }
    final double scale = map.def.stationScale;
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.station) {
        paintBoardStation(canvas, art, n.color!, Offset(n.x + 26 * scale, n.y), scale, alpha: nodeAlpha[n.id] ?? 1);
      }
    }
    for (final Train t in game.trains) {
      _train(canvas, t);
    }
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.tunnel) {
        paintBoardTunnel(canvas, art, world, Offset(n.x, n.y), glow: _glow(n), alpha: nodeAlpha[n.id] ?? 1);
      }
    }
    for (final TrackNode n in map.nodes.values) {
      if (n.type == NodeType.switchNode) {
        _switch(canvas, map, n, nodeAlpha[n.id] ?? 1);
      }
    }
    _effects(canvas);
  }

  void _switch(Canvas canvas, TrackMap map, TrackNode n, double alpha) {
    // the way of side [s], as an angle
    double way(int s) {
      final TrackEdge? e = map.edges[n.outs[math.min(s, n.outs.length - 1)]];
      if (e == null) {
        return 0;
      }
      final TrackPoint p = e.pointAt(math.min(70, e.len * 0.5));
      return math.atan2(p.y - n.y, p.x - n.x);
    }

    final int state = game.switches[n.id] ?? 0;
    final (double, int)? flip = flips[n.id];
    final double age = flip == null ? 9 : now - flip.$1;
    final double k = Curves.easeOut.transform((age / 0.16).clamp(0, 1));
    final int from = flip?.$2 ?? state;
    paintBoardSwitch(
      canvas,
      art,
      Offset(n.x, n.y),
      angle: lerpDouble(way(from), way(state), k)!,
      side: lerpDouble(from, state, k)!,
      pulse: math.max(0, 1 - age / 0.35),
      alpha: alpha,
    );
  }

  /// The light of a tunnel a train is about to leave.
  Color? _glow(TrackNode n) {
    if (game.expressWaiting(n.id)) {
      return (game.time * 7).floor().isOdd ? art.white : null;
    }
    if (game.mode != EndlessMode.play ||
        game.holdSpawns ||
        game.next.tunnel != n.id ||
        game.nextSpawnAt - game.time >= 1.4) {
      return null;
    }
    final NextTrain next = game.next;
    if (next.type == TrainType.fast) {
      return null;
    }
    return neutralTunnels || next.rainbow ? art.white : colors.train(next.colors.first);
  }

  void _train(Canvas canvas, Train t) {
    final List<(int, TrackPoint)> cars = game.carsOnTrack(t);
    final double blink = t.lost ? 0.45 + 0.55 * math.sin(game.time * 9).abs() : 1;
    for (int i = 1; i < cars.length; i++) {
      final TrackPoint a = cars[i - 1].$2;
      final TrackPoint b = cars[i].$2;
      canvas.line(a.x, a.y, b.x, b.y, art.ink.withValues(alpha: blink), 3.5);
    }
    for (final (int i, TrackPoint p) in cars) {
      final BoardCar kind = i == 0
          ? (t.type == TrainType.fast ? BoardCar.express : BoardCar.loco)
          : (t.type == TrainType.freight ? BoardCar.freight : BoardCar.passenger);
      canvas
        ..save()
        ..translate(p.x, p.y)
        ..rotate(p.angle);
      paintBoardCar(canvas, art, t.colors[i % t.colors.length], kind, alpha: blink);
      canvas.restore();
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
