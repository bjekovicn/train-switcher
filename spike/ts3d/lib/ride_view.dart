import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart';

import 'app/railway/domain/entities/train_color.dart';
import 'app/railway/domain/logic/vec.dart';
import 'app/ride/domain/entities/gift_kind.dart';
import 'app/ride/domain/logic/ride_game.dart';
import 'models.dart';
import 'worlds.dart';

double _lerp(double a, double b, double t) => a + (b - a) * t;
double _cl(double v, [double a = 0, double b = 1]) => math.max(a, math.min(b, v));
double _ease(double t) {
  final double c = _cl(t);
  return c * c * (3 - 2 * c);
}

double _hash(double n) {
  final double x = math.sin(n * 127.1 + 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

class _Particle {
  _Particle(this.p, this.v, this.color, this.life, this.size, {this.add = false, this.alpha = 1, this.grow = 0});

  final Vector3 p, v, color;
  final double life, size, alpha, grow;
  final bool add;
  double t = 0;
}

class _Batch {
  _Batch(this.mesh, this.node);

  final InstancedMesh mesh;
  final Node node;
}

class _JunctionView {
  _JunctionView(this.j, this.node);

  final Junction j;
  final Node node;
  final List<Node> lit = [];
  Node? gift;
  Node? bar;
  double? barT;
  double? servedT;
}

/// Draws a [RideGame] in 3D. 10 pixels of the simulation are 1 unit and the line runs towards -z.
class RideView {
  RideView(this.models);

  static const double unit = 10;
  static const double cell = 3.6;

  final Models models;
  final Scene scene = Scene();
  late final FmatMaterial model, scenery, signal, veilIn, veilOut, ground, glow, puff, shadow, lit;
  late final PreprocessedSky sky;
  late final Node _ground, _lead, _veilInNode, _veilOutNode;
  late final List<FmatMaterial> _all;
  late RideGame game;

  final List<Node> _train = [];
  String _trainKey = '';
  final Map<int, _JunctionView> _jv = {};
  final Map<String, _Batch> _batches = {};
  late final InstancedMesh _glowMesh, _puffMesh, _shadowMesh;
  final List<_Particle> _parts = [];
  final List<(Vector3, Vector3)> _lamps = [];
  List<(double, int)> _worlds = [(-1e9, 0)];
  final List<double> _gates = [];
  final List<(double, double)> _tunnels = [];
  final math.Random _rng = math.Random(4);
  int? _chunk;
  (Vector3, Vector3, double)? _exit;
  int _firstIndex = 0;
  double _camX = 0, _boost = 0, _slow = 0, _smoke = 0, _inT = 0, _camT = 0, _night = 1, _snow = 0, time = 0;
  final Vector3 right = Vector3(1, 0, 0), up = Vector3(0, 1, 0), fwd = Vector3(0, 0, -1);
  final Vector2 _bend = Vector2(0, 0.00135);
  final PerspectiveCamera camera = PerspectiveCamera(fovNear: 0.5, fovFar: 600);
  int drawCalls = 0, triangles = 0;

  Future<void> load() async {
    model = await loadFmatMaterial('assets/materials/model.fmat');
    scenery = await loadFmatMaterial('assets/materials/model.fmat');
    signal = await loadFmatMaterial('assets/materials/signal.fmat');
    veilIn = await loadFmatMaterial('assets/materials/veil.fmat');
    veilOut = await loadFmatMaterial('assets/materials/veil.fmat');
    ground = await loadFmatMaterial('assets/materials/ground.fmat');
    glow = await loadFmatMaterial('assets/materials/glow.fmat');
    puff = await loadFmatMaterial('assets/materials/puff.fmat');
    shadow = await loadFmatMaterial('assets/materials/shadow.fmat');
    lit = await loadFmatMaterial('assets/materials/lit.fmat');
    sky = await loadFmatSky('assets/materials/sky.fmat');
    _all = [model, scenery, signal, veilIn, veilOut, ground, glow, puff, shadow, lit];
    scene
      ..toneMapping = ToneMappingMode.linear
      ..skybox = Skybox(sky);
    _ground = _add(Node(mesh: Mesh(gridGeometry(66 * cell, 62 * cell, 66, 62), ground)));
    _lead = _add(Node(mesh: Mesh(gridGeometry(2.5, 30, 1, 16, uv: true), lit)));
    _veilInNode = _add(Node(mesh: Mesh(models['veil'], veilIn))..visible = false);
    _veilOutNode = _add(Node(mesh: Mesh(models['veil'], veilOut))..visible = false);
    final MeshGeometry sprite = spriteGeometry();
    _shadowMesh = _instanced(gridGeometry(1, 1, 1, 1, uv: true), shadow);
    _puffMesh = _instanced(sprite, puff);
    _glowMesh = _instanced(sprite, glow);
  }

  Node _add(Node n) {
    n.frustumCulled = false;
    scene.add(n);
    return n;
  }

  InstancedMesh _instanced(Geometry g, Material m) {
    final InstancedMesh mesh = InstancedMesh(geometry: g, material: m, sortTransparentInstances: false);
    _add(Node()..addComponent(InstancedMeshComponent(mesh)));
    return mesh;
  }

  void start(RideGame g, int world) {
    game = g;
    for (final _JunctionView v in _jv.values) {
      scene.remove(v.node);
    }
    _jv.clear();
    _gates.clear();
    _tunnels.clear();
    _parts.clear();
    _worlds = [(-1e9, world)];
    _firstIndex = g.junctions.first.index;
    _chunk = null;
    _camX = 0;
  }

  int get worldIndex => _worldAt(game.headX / unit);

  int _worldAt(double d) {
    int w = _worlds.first.$2;
    for (final (double at, int k) in _worlds) {
      if (d >= at) {
        w = k;
      }
    }
    return w;
  }

  List<double> get _rivers => [
    for (final Junction j in game.junctions) ...[
      if (j.river != null) j.river! / unit,
      if (j.drawbridge) (j.split + 98) / unit,
    ],
  ];

  double _height(double x, double d) {
    final double z = -d;
    double k = _ease((x.abs() - 16) / 30) * worlds[_worldAt(d)].amp;
    for (final double r in _rivers) {
      k *= _ease(((d - r).abs() - 3.2) / 7.8);
    }
    return (3 + 2.2 * math.sin(x * 0.13 + z * 0.07) + 1.8 * math.sin(z * 0.11 - x * 0.05) + 1.2 * math.sin(x * 0.31)) * k;
  }

  Node _part(Node parent, String name, Vector3 at, {FmatMaterial? material, double scale = 1}) {
    final Node n = Node(
      mesh: Mesh(models[name], material ?? model),
      localTransform: Matrix4.compose(at, Quaternion.identity(), Vector3.all(scale)),
    )..frustumCulled = false;
    parent.add(n);
    return n;
  }

  _JunctionView _build(Junction j) {
    final Node g = _add(Node(localTransform: Matrix4.translationValues(0, 0, -j.split / unit)));
    final _JunctionView v = _JunctionView(j, g);
    for (int a = 0; a < j.arms; a++) {
      final double x = j.offsets[a] / unit;
      final String side = x < -0.1 ? 'l' : 'r';
      _part(g, 'arm_${j.arms}_$a', Vector3.zero());
      v.lit.add(_part(g, 'lit_${j.arms}_$a', Vector3(0, 0.03, 0), material: lit)..visible = false);
      final double k = _stationScale(j.arms);
      _part(g, 'station_${j.stations[a].name}_$side', Vector3(x, 0, -j.length * 0.5 / unit), material: signal).localTransform =
          Matrix4.compose(Vector3(x, 0, -j.length * 0.5 / unit), Quaternion.identity(), Vector3(k, k, 1));
    }
    final Gift? gift = j.gift;
    if (gift != null) {
      v.gift = _part(g, 'gift_${gift.kind.name}', Vector3(j.offsets[gift.arm] / unit, 2.6, 0), scale: 1.35);
    }
    if (j.drawbridge) {
      _river(g, -98 / unit);
    }
    if (j.river != null) {
      _river(g, -(j.river! - j.split) / unit);
      _part(g, 'rail', Vector3(0, 0.07, -(j.river! - j.split) / unit));
    }
    final (double, double)? t = j.tunnel;
    if (t != null) {
      _tunnels.add((t.$1 / unit, t.$2 / unit));
    }
    final Junction? prev = game.junction(j.index - 1);
    if (prev != null && j.index > _firstIndex && (j.index - _firstIndex) % 6 == 0) {
      final double d = t != null ? (t.$1 + t.$2) / 2 / unit : prev.join / unit + 5;
      _worlds.add((d, (_worlds.last.$2 + 1) % worlds.length));
      if (t == null) {
        _gates.add(d);
      }
    }
    _chunk = null;
    return v;
  }

  double _stationScale(int arms) => arms > 3 ? 0.84 : (arms > 2 ? 0.93 : 1);

  late final MeshGeometry _riverGeo = gridGeometry(150, 5.2, 50, 1, color: linear(0x23A7E8), glow: 0.5);

  void _river(Node g, double z) {
    g.add(Node(mesh: Mesh(_riverGeo, model), localTransform: Matrix4.translationValues(0, 0.07, z))..frustumCulled = false);
  }

  void _put(String name, double x, double y, double z, {double ry = 0, double s = 1, double? sz, int? tint, Vector3? color, FmatMaterial? m}) {
    final _Batch b = _batches[name] ??= () {
      final InstancedMesh mesh = InstancedMesh(geometry: models[name], material: m ?? scenery);
      return _Batch(mesh, _add(Node()..addComponent(InstancedMeshComponent(mesh))));
    }();
    final Vector3 c = color ?? (tint == null ? Vector3.all(1) : linear(tint));
    b.mesh.addInstance(
      Matrix4.compose(Vector3(x, y, z), Quaternion.axisAngle(Vector3(0, 1, 0), ry), Vector3(s, s, sz ?? s)),
      color: Vector4(c.x, c.y, c.z, 1),
    );
  }

  /// Scenery is laid out again only when the train enters the next 10 units or a junction appears.
  void _fill(double head) {
    for (final _Batch b in _batches.values) {
      b.mesh.clearInstances();
    }
    _lamps.clear();
    final List<(double, double)> zones = [for (final Junction j in game.junctions) (j.split / unit - 5, j.join / unit + 5)];
    final List<double> rivers = _rivers;
    bool inZone(double d) => zones.any((z) => d > z.$1 && d < z.$2);
    bool inTunnel(double d) => _tunnels.any((t) => d > t.$1 - 8 && d < t.$2 + 8);
    bool nearGate(double d) => _gates.any((g) => (g - d).abs() < 5);
    bool nearRiver(double d) => rivers.any((r) => (r - d).abs() < 5);
    final int c0 = (head / 10).floor();
    for (int c = c0 - 5; c < c0 + 13; c++) {
      final World w = worlds[_worldAt(c * 10 + 5)];
      for (int pi = 0; pi < w.props.length; pi++) {
        final PropRow r = w.props[pi];
        final int n = r.tries.ceil();
        for (int i = 0; i < n; i++) {
          final double h = c * 97.3 + pi * 13.7 + i * 3.1;
          if (_hash(h) > r.tries / n) {
            continue;
          }
          final double d = c * 10 + _hash(h + 1) * 10, sd = _hash(h + 2) < 0.5 ? -1 : 1, q = _hash(h + 3);
          final double ax = r.x0 + (r.x1 - r.x0) * q * (r.x1 > 40 ? math.sqrt(q) * 0.5 + 0.5 : 1), x = sd * ax;
          final bool flower = r.model == 'flower', sea = r.model == 'isle' || r.model == 'boat';
          if ((inZone(d) && (ax < 17.5 || flower)) || (inTunnel(d) && ax < 38) || (nearGate(d) && ax < 33) || nearRiver(d)) {
            continue;
          }
          if (w.amp < 0 && !sea && ax > 20) {
            continue;
          }
          _put(
            r.model, x, sea ? -1.1 : _height(x, d) - 0.1, -d,
            ry: switch (r.model) {
              'tower' || 'block' => 0,
              'cabin' || 'hut' => -sd * 0.7 + 0.2,
              _ => _hash(h + 5) * 6.28,
            },
            s: r.s0 + (r.s1 - r.s0) * _hash(h + 4),
            tint: r.tint,
          );
        }
      }
      final double d = c * 10;
      if (!inZone(d) && !inTunnel(d) && !nearRiver(d) && !nearGate(d)) {
        _put('lamp', -4, 0, -d);
        _lamps.add((Vector3(-3.1, 3.6, -d), w.halo));
      }
    }
    for (final double d in _gates) {
      if (d > head - 40 && d < head + 130) {
        _put('gate', 0, -1, -d, s: 1.5);
      }
    }
    for (final (double a, double b) in _tunnels) {
      if (b > head - 40 && a < head + 130) {
        final int n = math.max(1, ((b - a) / 6).round());
        final double l = (b - a) / n;
        for (int i = 0; i < n; i++) {
          final double d = a + i * l;
          if (d > head - 48 && d < head + 150) {
            _put('tube', 0, 0, -d, sz: l / 6);
            if (d > head - 30 && d < head + 90) {
              _lamps
                ..add((Vector3(-7.2, 5.3, -d - l / 2), linear(0xFFC766)))
                ..add((Vector3(7.2, 5.3, -d - l / 2), linear(0xFFC766)));
            }
          }
        }
        final int hn = math.max(1, ((b - a) / 10).round());
        final double hl = (b - a) / hn;
        for (int i = 0; i < hn; i++) {
          final double d = a + i * hl;
          if (d > head - 60 && d < head + 150) {
            final World w = worlds[_worldAt(d + hl / 2)];
            _put('hill', 0, 0, -d, sz: hl / 10, color: i.isOdd ? w.g1 : w.g2);
          }
        }
        _put('portal', 0, 0, -a);
        _put('portal', 0, 0, -b, ry: math.pi);
        _put('slope', 0, 0, -a, color: worlds[_worldAt(a)].g1);
        _put('slope', 0, 0, -b, ry: math.pi, color: worlds[_worldAt(b)].g1);
      }
    }
    void seg(double from, double to) {
      final double a = math.max(from, head - 48), b = math.min(to, head + 132);
      if (b <= a) {
        return;
      }
      final int n = ((b - a) / 4).ceil();
      final double l = (b - a) / n;
      for (int i = 0; i < n; i++) {
        _put('tile', 0, 0, -(a + i * l), sz: l / 4, m: model);
      }
    }

    double x = -1e6;
    for (final Junction j in game.junctions) {
      seg(x, j.split / unit);
      x = j.join / unit;
    }
    seg(x, 1e6);
    for (final Junction j in game.junctions) {
      for (int a = 0; a < j.arms; a++) {
        final double ox = j.offsets[a] / unit, sd = ox < -0.1 ? -1 : 1;
        for (int k = 0; k < (a < j.waiting.length ? j.waiting[a] : 0); k++) {
          _put('person_${j.stations[a].name}', ox + sd * 2.95 * _stationScale(j.arms), 0.75, -j.split / unit - 12 - k * 1.15, s: 1.25, m: signal);
        }
      }
    }
    for (final _Batch b in _batches.values) {
      b.node.visible = b.mesh.instanceCount > 0;
    }
  }

  void _light(double head) {
    int gi = 0;
    for (int i = 0; i < _worlds.length; i++) {
      if (head >= _worlds[i].$1 - 22) {
        gi = i;
      }
    }
    final World b = worlds[_worlds[gi].$2], a = gi > 0 ? worlds[_worlds[gi - 1].$2] : b;
    final double k = gi > 0 ? _ease((head - _worlds[gi].$1 + 22) / 26) : 1;
    int gn = _worlds.indexWhere((g) => g.$1 > head - 45);
    if (gn < 0) {
      gn = _worlds.length - 1;
    }
    final World gb = gn > 0 ? worlds[_worlds[gn].$2] : b, ga = gn > 0 ? worlds[_worlds[gn - 1].$2] : b;
    Vector3 mix(Vector3 x, Vector3 y, double t) => x * (1 - t) + y * t;
    ground.parameters
      ..setVec3('g1a', ga.g1)
      ..setVec3('g2a', ga.g2)
      ..setVec3('g3a', ga.g3)
      ..setVec3('g1b', gb.g1)
      ..setVec3('g2b', gb.g2)
      ..setVec3('g3b', gb.g3)
      ..setVec4('amp_kind', Vector4(ga.amp, gb.amp, ga.city, gb.city))
      ..setVec2('gate_time', Vector2(gn > 0 ? _worlds[gn].$1 : 20000, time % 628));
    final List<double> rv = [..._rivers, 20000, 20000, 20000];
    ground.parameters.setVec3('cam_pos', camera.position);
    ground.parameters.setVec3('rivers', Vector3(rv[0], rv[1], rv[2]));
    final Vector3 hor = mix(a.hor, b.hor, k);
    sky.parameters
      ..setVec3('top', mix(a.top, b.top, k))
      ..setVec3('mid', mix(a.mid, b.mid, k))
      ..setVec3('hor', hor)
      ..setVec3('sun', mix(a.sun, b.sun, k))
      ..setVec3('s1', mix(a.s1, b.s1, k))
      ..setVec3('s2', mix(a.s2, b.s2, k))
      ..setVec2('sun_at', a.sunAt * (1 - k) + b.sunAt * k)
      ..setVec4('k', Vector4(_lerp(a.stars, b.stars, k), _lerp(a.aurora, b.aurora, k), _lerp(a.city, b.city, k), _lerp(a.cloud, b.cloud, k)))
      ..setVec4('misc', Vector4(time % 628, _inT, head * 0.00035, _slow));
    final Vector3 fog = mix(hor, linear(0x0B1030), _inT);
    final Vector2 range = Vector2(_lerp(54, 40, _inT), _lerp(124, 120, _inT));
    // three.js divides light by pi for a matt surface; the numbers of the prototype are kept
    final double hemi = _lerp(_lerp(a.hemi, b.hemi, k), 0.85, _inT) / math.pi;
    final double sun = _lerp(_lerp(a.lightPower, b.lightPower, k), 0.3, _inT) / math.pi;
    final Vector3 hs = mix(a.hemiSky, b.hemiSky, k) * hemi, hg = mix(a.hemiGround, b.hemiGround, k) * hemi, sc = mix(a.light, b.light, k) * sun;
    for (final FmatMaterial m in _all) {
      m.parameters
        ..setVec3('cam_right', right)
        ..setVec3('cam_up', up)
        ..setVec3('cam_fwd', fwd)
        ..setVec2('bend', _bend)
        ..setVec3('fog_color', fog)
        ..setVec2('fog_range', range);
    }
    for (final FmatMaterial m in [model, scenery, ground]) {
      m.parameters
        ..setVec3('hemi_sky', hs)
        ..setVec3('hemi_ground', hg)
        ..setVec3('sun_color', sc)
        ..setVec3('sun_dir', Vector3(17, 34, 13).normalized())
        ..setFloat('slow', m == model ? 0 : _slow);
    }
    lit.parameters.setFloat('time', (time * 1.7) % 1);
    _snow = _lerp(a.snow, b.snow, k) * (1 - _inT);
    _night = math.max(_inT, _lerp(a.amp < 0 ? 0 : 1, b.amp < 0 ? 0 : 1, k));
  }

  void _sprite(InstancedMesh m, Vector3 p, Vector3 c, double alpha, double s) {
    m.addInstance(
      Matrix4(right.x * s, right.y * s, right.z * s, 0, up.x * s, up.y * s, up.z * s, 0, -fwd.x, -fwd.y, -fwd.z, 0, p.x, p.y, p.z, 1),
      color: Vector4(c.x, c.y, c.z, alpha),
    );
  }

  void frame(double dt, Size size) {
    time += dt;
    final double head = game.headX / unit, v = game.speed / unit, hz = -head;
    for (final Junction j in game.junctions) {
      _jv[j.index] ??= _build(j);
    }
    _jv.removeWhere((i, w) {
      final bool gone = !game.junctions.contains(w.j);
      if (gone) {
        scene.remove(w.node);
      }
      return gone;
    });
    final int chunk = (head / 10).floor();
    if (chunk != _chunk) {
      _chunk = chunk;
      _fill(head);
    }
    _inT = 0;
    _camT = 0;
    _exit = null;
    _veilInNode.visible = false;
    _veilOutNode.visible = false;
    for (final (double a, double b) in _tunnels) {
      _inT = math.max(_inT, math.min(_ease((head - a + 2) / 18), _ease((b + 4 - head) / 16)));
      _camT = math.max(_camT, math.min(_ease((head - a + 12) / 26), _ease((b + 48 - head) / 16)));
      // darkness seen from outside, daylight at the end seen from inside
      if (head > a - 130 && head < a + 2) {
        _veilInNode
          ..visible = true
          ..localTransform = Matrix4.translationValues(0, 0, -a - 1);
        final Vector3 c = linear(0x0A0E2A);
        veilIn.parameters.setVec4('tint', Vector4(c.x, c.y, c.z, _ease((a - head) / 26)));
      }
      if (head > a - 4 && head < b) {
        final Vector3 c = worlds[_worldAt(b + 1)].hor;
        final double k = _ease((head - a + 4) / 14) * _ease((b - head) / 30);
        _veilOutNode
          ..visible = true
          ..localTransform = Matrix4.translationValues(0, 0, -b + 0.5);
        veilOut.parameters.setVec4('tint', Vector4(c.x, c.y, c.z, k));
        _exit = (Vector3(0, 6, -b + 2), c, 0.8 * k);
      }
    }
    _slow = _lerp(_slow, game.slow ? 1 : 0, math.min(1, dt * 6));
    _ground.localTransform = Matrix4.translationValues(0, 0, ((hz - 66) / cell).roundToDouble() * cell);

    // the train
    final List<String> ids = ['loco_rush', for (final TrainColor c in game.cars) 'car_${c.name}'];
    if (ids.join() != _trainKey) {
      _trainKey = ids.join();
      _train.forEach(scene.remove);
      _train
        ..clear()
        ..addAll([for (final String id in ids) _add(Node(mesh: Mesh(models[id], id.startsWith('car') ? signal : model)))]);
    }
    _shadowMesh.clearInstances();
    // smaller cars closer together than in the 2D game (looks only: the rules know just the head)
    const double gap = 40, size3d = 0.78;
    double lx = 0, lz = 0, la = 0;
    for (int i = 0; i < _train.length; i++) {
      final double tx = game.headX - i * gap;
      final TrackPoint p = TrackPoint(tx, game.pathY(tx), math.atan2(game.pathY(tx + 3) - game.pathY(tx - 3), 6));
      final double x = (p.y - game.cfg.trackY) / unit, z = -p.x / unit + 2.2 - (i == 0 ? 0.25 : 0);
      final Matrix4 at = Matrix4.translationValues(x, 0.5 + math.sin(time * (6 + v * 0.35) + i * 1.3).abs() * 0.05, z)
        ..rotateY(-p.angle)
        ..rotateZ(math.sin(time * 5 + i) * 0.012 - p.angle * 0.09)
        ..scaleByVector3(Vector3.all(size3d));
      _train[i].localTransform = at;
      _shadowMesh.addInstance(Matrix4.translationValues(x - 0.5, 0.58, z - 0.4)..rotateY(-p.angle)..scaleByVector3(Vector3(3.7, 1, 5.1)), color: Vector4(1, 1, 1, 0.5));
      if (i == 0) {
        lx = x;
        lz = z;
        la = p.angle;
      }
    }
    _camera(head, v, lx, dt, size);
    _light(head);

    // junctions
    final Junction? active = game.active;
    for (final _JunctionView w in _jv.values) {
      final Junction j = w.j;
      final double dist = j.split / unit - head;
      final bool free = (game.rocket && j == active) || j.rocket;
      for (int a = 0; a < j.arms; a++) {
        w.lit[a].visible = (a == j.current || free) && dist < 105;
      }
      final Gift? g = j.gift;
      if (g != null && w.gift != null) {
        final bool shown = g.takenT == null;
        w.gift!.visible = shown;
        if (shown) {
          final Vector3 p = Vector3(j.offsets[g.arm] / unit, 2.7 + math.sin(time * 3) * 0.25, -(g.x - j.split) / unit);
          w.gift!.localTransform = Matrix4.compose(p, Quaternion.axisAngle(Vector3(0, 1, 0), time * 2.4), Vector3.all(1.35));
        }
      }
      if (j.closed != null && j.revealT != null) {
        w.bar ??= _part(w.node, j.drawbridge ? 'lift' : 'barrier', Vector3.zero());
        w.barT ??= time;
        final double s = j.drawbridge ? game.cfg.drawbridgeAt : game.cfg.barrierAt, k = _ease((time - w.barT!) / 0.45);
        final Vector3 p = Vector3(j.offsets[j.closed!] * game.armShape(s) / unit, j.drawbridge ? 0.5 : 0.2, -s / unit);
        w.bar!.localTransform = j.drawbridge
            ? (Matrix4.translation(p)..rotateX(k * 0.85))
            : Matrix4.compose(p, Quaternion.identity(), Vector3.all(0.2 + 0.95 * k));
      }
    }
    _lead.visible = false;
    if (active != null) {
      final double a = math.max(head + 3, active.split / unit - 30), l = active.split / unit - a;
      if (l > 0.5 && a - head < 60) {
        _lead
          ..visible = true
          ..localTransform = (Matrix4.translationValues(0, 0.59, -a - l / 2)..scaleByVector3(Vector3(1, 1, l / 30)));
      }
    }
    _effects(head, hz, v, lx, lz, la, dt);
  }

  void _effects(double head, double hz, double v, double lx, double lz, double la, double dt) {
    _glowMesh.clearInstances();
    _puffMesh.clearInstances();
    for (final (Vector3 p, Vector3 c) in _lamps) {
      if (p.z < hz + 34) {
        _sprite(_glowMesh, p, c, 0.62 * _night, 5.5);
      }
    }
    if (_exit case final (Vector3, Vector3, double) e) {
      _sprite(_glowMesh, e.$1, e.$2, e.$3, 26);
    }
    final double c = math.cos(la), s = -math.sin(la);
    for (final double q in const [-0.95, 0.95]) {
      _sprite(_glowMesh, Vector3(lx + q * c * 0.78 - 2.2 * s, 2, lz - q * s - 2.2 * c), linear(0xFFF0B0), 0.55, 2.4);
    }
    for (final _JunctionView w in _jv.values) {
      final double dist = w.j.split / unit - head;
      if (dist < 95 && dist > -45) {
        for (final double o in w.j.offsets) {
          _sprite(_glowMesh, Vector3(o / unit + (o < -1 ? -4 : 4), 5, -w.j.split / unit - 17.6), linear(0xFFE39A), 0.35 * _night, 5);
        }
        final Gift? g = w.j.gift;
        if (g != null && g.takenT == null) {
          _sprite(_glowMesh, Vector3(w.j.offsets[g.arm] / unit, 2.7, -g.x / unit), linear(g.kind == GiftKind.life ? 0xFF5C7A : 0x5CC8FF), 0.55, 8.5);
        }
      }
    }
    _smoke += dt * 7 * (0.6 + v / 40);
    while (_smoke > 1) {
      _smoke--;
      _parts.add(_Particle(Vector3(lx + 0.7, 4.7, lz + 2.1), Vector3(_rng.nextDouble() * 1.4 - 0.7, 3 + _rng.nextDouble(), -v * 0.45), linear(0xD8E0F5), 0.8, 0.8, alpha: 0.4, grow: 2.2));
    }
    if (game.rocket) {
      for (int i = 0; i < 4; i++) {
        final Vector3 p = _train.last.localTransform.getTranslation();
        _parts.add(_Particle(Vector3(p.x + _rng.nextDouble() * 2 - 1, 1.2 + _rng.nextDouble() * 1.4, p.z + 2.4), Vector3(_rng.nextDouble() * 4 - 2, _rng.nextDouble() * 3, -v + 26), linear(const [0xFF5A1F, 0xFFB020, 0xFFE9A0][i % 3]), 0.4, 2.6, add: true));
      }
    }
    for (int i = 0; i < (150 * _snow).floor(); i++) {
      final double z = (_hash(i * 1.0) * 60 + time * 2 + head) % 60;
      final Vector3 p = Vector3((_hash(i + 500.0) - 0.5) * 60 + math.sin(time + i) * 1.2, 26 - ((_hash(i + 900.0) * 26 + time * 4.5) % 26), hz + 18 - (60 - z));
      _sprite(_puffMesh, p, Vector3.all(1), 0.9, 0.28 + _hash(i + 70.0) * 0.25);
    }
    for (final _Particle p in _parts) {
      p
        ..t += dt
        ..p.addScaled(p.v, dt);
      final double k = p.t / p.life;
      if (k < 1) {
        _sprite(p.add ? _glowMesh : _puffMesh, p.p, p.color, p.alpha * (1 - k * k), p.size * (1 + p.grow * k));
      }
    }
    _parts.removeWhere((p) => p.t >= p.life);
  }

  void _camera(double head, double v, double lx, double dt, Size size) {
    final double hz = -head, sp = _cl((v - 12) / 50);
    final bool tall = size.height > size.width * 1.05;
    _camX = _lerp(_camX, lx, math.min(1, dt * 5));
    final double cx = _camX * 0.42, xc = math.max(0, _train.length - 4) * 3.4;
    _boost = _lerp(_boost, game.rocket ? 1 : 0, math.min(1, dt * 3));
    final Vector3 p = tall ? Vector3(cx, 27.5, hz + 38 + xc) : Vector3(cx, 20.4 - sp * 1.2, hz + 36 + xc);
    final Vector3 q = tall ? Vector3(cx * 0.7, 2, hz - 15) : Vector3(cx * 0.65, 1.8, hz - 11);
    p
      ..x *= 1 - _camT
      ..y = _lerp(p.y, 9.2, _camT)
      ..z = _lerp(p.z, hz + 31, _camT);
    q.y = _lerp(q.y, 2.4, _camT);
    camera
      ..position = p
      ..target = q
      ..fovRadiansY = (tall ? 58 + sp * 6 + _boost * 8 : 46 + sp * 8 + _boost * 10) * math.pi / 180;
    fwd.setFrom((q - p).normalized());
    right.setFrom(fwd.cross(Vector3(0, 1, 0)).normalized());
    up.setFrom(right.cross(fwd));
    _bend.setValues(math.sin(head * 0.0085) * 0.0011, 0.00135);
  }

  /// Where a world point is on the screen, with the bend of the shaders; null behind the camera.
  (Offset, double)? project(Vector3 at, Size size) {
    final Vector3 rel = at - camera.position;
    final double z = rel.dot(fwd);
    if (z < 1) {
      return null;
    }
    final double b = math.max(0, z - 24), f = 1 / math.tan(camera.fovRadiansY / 2);
    final double x = rel.dot(right) + _bend.x * b * b, y = rel.dot(up) - _bend.y * b * b;
    return (Offset(size.width / 2 + x / z * f * size.height / 2, size.height / 2 - y / z * f * size.height / 2), f / z * size.height / 2);
  }
}
