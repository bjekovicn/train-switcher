import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart' hide Image;

import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/logic/score_effect.dart';
import '/app/railway/domain/logic/vec.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/extensions/train_color_values.dart';
import '/ui/shared/widgets/painting/board/board_car_paint.dart';
import '/ui/shared/widgets/painting/board/board_land_paint.dart';
import '/ui/shared/widgets/painting/board/board_place_paint.dart';
import '/ui/shared/widgets/painting/board/board_switch_paint.dart';
import '/ui/shared/widgets/painting/board/board_track_paint.dart';
import '/ui/shared/widgets/painting/effect_paint.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/land/land_air_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

/// Draws the endless map (Junction) in world units (720 × 400): tunnels on the left, stations on the right, and the land
/// of the level round them in the evening.
class EndlessPainter extends CustomPainter {
  EndlessPainter({
    required this.game,
    required this.art,
    required this.scoreStyle,
    required this.clock,
    required this.flips,
    required super.repaint,
    this.land = Land.spring,
    this.neutralTunnels = false,
  });

  /// Junction (Nick 10.12.): the tunnel glows neutral before a train leaves, so its colour is seen only once it is out.
  final bool neutralTunnels;

  final EndlessGame game;
  final ArtPalette art;
  final TextStyle scoreStyle;
  final double Function() clock;

  /// The land the map lies in.
  final Land land;

  AppColors get colors => art.app;

  /// Read when the frame is painted, never stored: the painter outlives many frames.
  double get now => clock();

  /// When each lever was last flipped (wall clock seconds) and from which side, for its swing.
  final Map<String, (double, int)> flips;

  // The land with every track that is always there: hundreds of shapes, so it is made into one image. One for the whole
  // app, because only one map is on the screen.
  static (MapDef, Land, Size, Image)? _board;

  /// Sharper than the units of the stage, which is drawn larger on every phone.
  static const double _sharp = 2.4;

  Image _boardOf(TrackMap map, Size size) {
    final (MapDef, Land, Size, Image)? known = _board;
    if (known != null && known.$1 == map.def && known.$2 == land && known.$3 == size) {
      return known.$4;
    }
    known?.$4.dispose();
    for (final (Image image, _) in _setTracks.values) {
      image.dispose();
    }
    _setTracks.clear();
    final Rect all = _area(size);
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..scale(_sharp)
      ..translate(-all.left, -all.top);
    paintBoardLand(canvas, art, land, map, size);
    paintTrackBeds(canvas, art, map.edges.values.where((e) => !map.nodes[e.from]!.rush));
    final Picture picture = recorder.endRecording();
    final Image made = picture.toImageSync((all.width * _sharp).round(), (all.height * _sharp).round());
    picture.dispose();
    _board = (map.def, land, size, made);
    return made;
  }

  // The white rails of every track of the board, each drawn once: strokes along a curve are the dearest thing on the map,
  // and all of them were drawn again every frame.
  static final Map<String, (Image, Rect)> _setTracks = {};

  /// One pixel of the picture to about one of the phone: the rails are thin.
  static const double _sharpRails = 3;

  void _paintSetTrack(Canvas canvas, TrackEdge e, double alpha) {
    final (Image image, Rect area) = _setTracks[e.id] ??= _setTrackOf(e);
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      area,
      Paint()
        ..filterQuality = FilterQuality.low
        ..color = art.white.withValues(alpha: alpha),
    );
  }

  (Image, Rect) _setTrackOf(TrackEdge e) {
    final Rect track = setTrackArea(e);
    final int width = (track.width * _sharpRails).ceil();
    final int height = (track.height * _sharpRails).ceil();
    final PictureRecorder recorder = PictureRecorder();
    final Canvas canvas = Canvas(recorder)
      ..scale(_sharpRails)
      ..translate(-track.left, -track.top);
    paintSetTrack(canvas, art, e);
    final Picture picture = recorder.endRecording();
    final Image made = picture.toImageSync(width, height);
    picture.dispose();
    return (made, track.topLeft & Size(width / _sharpRails, height / _sharpRails));
  }

  // As far as phones wider or higher than the stage show; the edges of the image go on past it.
  static Rect _area(Size size) =>
      Rect.fromLTRB(-boardOverscan, -boardOverscan / 2, size.width + boardOverscan, size.height + boardOverscan / 2);

  @override
  void paint(Canvas canvas, Size size) {
    TrackMap map = game.map;
    final Map<String, double> nodeAlpha = {};
    final Map<String, double> edgeAlpha = {};
    final bool morphing = game.mode == EndlessMode.morph && game.morphFrom != null;
    if (morphing) {
      final double t = game.morphT;
      final double e = t < 0.5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2;
      map = _morph(game.morphFrom!, game.morphTo!, e, nodeAlpha, edgeAlpha);
      paintBoardLand(canvas, art, land, map, size);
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
      final Image board = _boardOf(map, size);
      canvas.drawImageRect(
        board,
        Rect.fromLTWH(0, 0, board.width.toDouble(), board.height.toDouble()),
        _area(size),
        Paint()..filterQuality = FilterQuality.medium,
      );
      for (final TrackEdge e in map.edges.values) {
        if (map.nodes[e.from]!.rush && edgeAlpha[e.id]! > 0) {
          paintTrackBeds(canvas, art, [e], alpha: edgeAlpha[e.id]!);
        }
      }
    }
    paintLandAir(canvas, art, land, now, (Offset.zero & size).inflate(110));
    for (final TrackEdge e in map.edges.values) {
      final TrackNode from = map.nodes[e.from]!;
      final double a = edgeAlpha[e.id] ?? 1;
      if (a > 0 && (from.type != NodeType.switchNode || from.outs[game.switches[from.id] ?? 0] == e.id)) {
        morphing ? paintSetTrack(canvas, art, e, alpha: a) : _paintSetTrack(canvas, e, a);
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
        paintBoardTunnel(
          canvas,
          art,
          land.colors(art).stone,
          Offset(n.x, n.y),
          glow: _glow(n),
          alpha: nodeAlpha[n.id] ?? 1,
        );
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
    if (t.gold) {
      _gold(canvas, cars, blink);
    }
  }

  // A golden train: a golden frame round every car and stars on the wagons, all glinting.
  void _gold(Canvas canvas, List<(int, TrackPoint)> cars, double alpha) {
    final double shine = 0.5 + 0.5 * math.sin(now * 6);
    final Color gold = Color.lerp(art.scene.gold, art.scene.lampLight, shine * 0.6)!.withValues(alpha: alpha);
    for (final (int i, TrackPoint p) in cars) {
      canvas
        ..save()
        ..translate(p.x, p.y)
        ..rotate(p.angle)
        ..drawPath(roundedPath(-11.5, -9.5, i == 0 ? 25 : 23, 19, 5), pen(gold, 3));
      if (i > 0) {
        final Path star = Path();
        for (int k = 0; k < 10; k++) {
          final double r = k.isEven ? 6.6 : 2.9;
          final double a = -math.pi / 2 + k * math.pi / 5 - p.angle;
          k == 0 ? star.moveTo(math.cos(a) * r, math.sin(a) * r) : star.lineTo(math.cos(a) * r, math.sin(a) * r);
        }
        canvas.inked(star..close(), gold, art.ink.withValues(alpha: alpha), 1.3);
      }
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
          scoreStyle.copyWith(color: e.color == null ? art.scene.gold : colors.train(e.color!)),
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
