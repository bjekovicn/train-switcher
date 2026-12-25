import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scene/scene.dart';
import 'package:vector_math/vector_math.dart' show Vector3;

import 'app/railway/domain/entities/train_color.dart';
import 'app/ride/domain/logic/ride_game.dart';
import 'models.dart';
import 'ride_view.dart';

/// A trial of the 3D look on a real phone: the rules of the game, the new scene and a speed meter. Not the game itself.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: TrialScreen()));
}

const Map<TrainColor, Color> discColors = {
  TrainColor.red: Color(0xFFE02020),
  TrainColor.blue: Color(0xFF1F6FFF),
  TrainColor.yellow: Color(0xFFFFD21F),
  TrainColor.green: Color(0xFF16A34A),
  TrainColor.pink: Color(0xFFFF5CC8),
  TrainColor.orange: Color(0xFFFF8A00),
  TrainColor.white: Color(0xFFFAFAF7),
  TrainColor.black: Color(0xFF0E0E10),
};

/// Frame times of the last seconds.
class Meter {
  final List<ui.FrameTiming> _t = [];

  void add(List<ui.FrameTiming> t) {
    _t.addAll(t);
    if (_t.length > 3000) {
      _t.removeRange(0, _t.length - 3000);
    }
  }

  void clear() => _t.clear();

  /// Frames per second, the slowest 1 in 20 frame gap, and average UI and raster time, in ms.
  ({double fps, double slow, double ui, double raster}) read([int last = 120]) {
    final List<ui.FrameTiming> t = _t.length > last ? _t.sublist(_t.length - last) : _t;
    if (t.length < 3) {
      return (fps: 0, slow: 0, ui: 0, raster: 0);
    }
    int at(ui.FrameTiming f) => f.timestampInMicroseconds(ui.FramePhase.rasterFinish);
    final List<double> gaps = [for (int i = 1; i < t.length; i++) (at(t[i]) - at(t[i - 1])) / 1000]..sort();
    double avg(int Function(ui.FrameTiming) f) => t.map(f).reduce((a, b) => a + b) / t.length / 1000;
    return (
      fps: (t.length - 1) * 1e6 / math.max(1, at(t.last) - at(t.first)),
      slow: gaps[(gaps.length * 0.95).floor().clamp(0, gaps.length - 1)],
      ui: avg((f) => f.buildDuration.inMicroseconds),
      raster: avg((f) => f.rasterDuration.inMicroseconds),
    );
  }
}

class TrialScreen extends StatefulWidget {
  const TrialScreen({super.key});

  @override
  State<TrialScreen> createState() => _TrialScreenState();
}

class _TrialScreenState extends State<TrialScreen> {
  static const List<double> scales = [1, 0.75, 0.5];
  static const double testSeconds = 12;

  final Meter meter = Meter();
  final ValueNotifier<int> tick = ValueNotifier(0);
  RideView? view;
  Object? error;
  bool auto = true;
  int quality = 0;
  int world = 0;
  double? testT;
  final List<String> results = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addTimingsCallback(meter.add);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeTimingsCallback(meter.add);
    tick.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      await Scene.initializeStaticResources();
      final RideView v = RideView(await Models.load());
      await v.load();
      v.start(RideGame(seed: 5), world);
      if (Uri.base.queryParameters['shot'] case final String s) {
        final List<double> q = s.split(',').map(double.parse).toList();
        world = q[0].toInt();
        v.start(RideGame(seed: q[2].toInt(), autopilot: true, startStage: q[3].toInt()), world);
        // optional: stop when a tunnel is this many pixels away (negative: that far inside)
        bool atTunnel() => v.game.junctions.any((j) => j.tunnel != null && j.tunnel!.$1 - v.game.headX < q[4] && j.tunnel!.$2 > v.game.headX);
        for (double t = 0; q.length > 4 ? t < 900 && !atTunnel() : t < q[1]; t += 1 / 30) {
          v.game.update(1 / 30);
          v.game.events.clear();
          v.frame(1 / 30, const Size(900, 415));
        }
        freeze = true;
      }
      setState(() => view = v);
    } on Object catch (e, s) {
      debugPrint('$e\n$s');
      setState(() => error = e);
    }
  }

  bool freeze = false;

  void _restart({required bool fast}) => view!.start(
    RideGame(seed: DateTime.now().millisecond, startStage: fast ? 4 : 0),
    world,
  );

  void _onTick(Duration _, double delta) {
    final RideView v = view!;
    final double dt = freeze ? 0 : math.min(delta, 0.05);
    final RideGame g = v.game;
    if (auto) {
      g.botStep();
    }
    g
      ..update(dt)
      ..events.clear();
    if (g.over) {
      _restart(fast: testT != null);
    }
    v.frame(dt, MediaQuery.sizeOf(context));
    if (testT case final double t) {
      testT = t + delta;
      if (t + delta > testSeconds) {
        _nextTest();
      }
    }
    tick.value++;
  }

  void _startTest() => setState(() {
    results.clear();
    auto = true;
    world = 0;
    _setTest(0);
  });

  void _setTest(int q) {
    quality = q;
    view!.scene.renderScale = scales[q];
    testT = 0;
    world = const [0, 2, 0][q];
    _restart(fast: true);
    meter.clear();
  }

  void _nextTest() {
    final r = meter.read(100000);
    results.add('${(scales[quality] * 100).round()}%:  ${r.fps.toStringAsFixed(0)} FPS,  spori ${r.slow.toStringAsFixed(0)} ms,  UI ${r.ui.toStringAsFixed(1)},  crtanje ${r.raster.toStringAsFixed(1)}');
    setState(() {
      if (quality + 1 < scales.length) {
        _setTest(quality + 1);
      } else {
        testT = null;
        quality = 0;
        view!.scene.renderScale = 1;
      }
    });
  }

  void _tap(TapUpDetails d) {
    final Junction? j = view?.game.active;
    if (auto || j == null) {
      return;
    }
    final Size size = MediaQuery.sizeOf(context);
    int best = 0;
    double bestD = double.infinity;
    for (int a = 0; a < j.arms; a++) {
      final (Offset, double)? p = view!.project(_disc(j, a), size);
      final double x = p?.$1.dx ?? size.width * (a + 0.5) / j.arms;
      if ((x - d.localPosition.dx).abs() < bestD) {
        bestD = (x - d.localPosition.dx).abs();
        best = a;
      }
    }
    view!.game.tap(best);
  }

  @override
  Widget build(BuildContext context) {
    final RideView? v = view;
    if (v == null) {
      return ColoredBox(
        color: const Color(0xFF141B45),
        child: Center(child: Text(error == null ? 'Učitavam 3D…' : 'Greška: $error', style: const TextStyle(color: Colors.white, fontSize: 16))),
      );
    }
    return Scaffold(
      body: GestureDetector(
        onTapUp: _tap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SceneView(v.scene, cameraBuilder: (_) => v.camera, onTick: _onTick),
            CustomPaint(painter: _SignPainter(v, tick)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ValueListenableBuilder(
                  valueListenable: tick,
                  builder: (_, int n, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Readout(meter: meter, tick: n, kmh: v.game.kmh, left: testT == null ? null : testSeconds - testT!, step: quality + 1),
                      if (results.isNotEmpty) _Panel(results.join('\n')),
                      const Spacer(),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Button(testT == null ? 'TEST 36 s' : 'Test traje…', testT == null ? _startTest : null, gold: true),
                          _Button(auto ? 'Vozi sam' : 'Vozim ja', () => setState(() => auto = !auto)),
                          _Button('Svijet', testT != null ? null : () {
                            world = (world + 1) % 5;
                            _restart(fast: false);
                          }),
                          _Button('Rezolucija ${(scales[quality] * 100).round()}%', testT != null ? null : () => setState(() {
                            quality = (quality + 1) % scales.length;
                            v.scene.renderScale = scales[quality];
                          })),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Vector3 _disc(Junction j, int a) => Vector3(j.offsets[a] / 10, 10, -(j.split + j.length * 0.5 - 38) / 10);

/// The colour discs over the stations: gold ring on the chosen track, a tick while no track is wrong.
class _SignPainter extends CustomPainter {
  _SignPainter(this.view, ValueNotifier<int> tick) : super(repaint: tick);

  final RideView view;

  @override
  void paint(Canvas canvas, Size size) {
    final RideGame g = view.game;
    for (final Junction j in g.junctions.reversed) {
      final double dist = (j.split - g.headX) / 10;
      final (double, double)? t = j.tunnel;
      if (dist > 82 || dist < -14 || (j != g.active && j.locked == null && dist > 60) || (t != null && g.headX < t.$2 - 60)) {
        continue;
      }
      final bool free = (g.rocket && j == g.active) || j.rocket;
      for (int a = 0; a < j.arms; a++) {
        final (Offset, double)? p = view.project(_disc(j, a), size);
        if (p == null) {
          continue;
        }
        final bool on = a == j.current;
        final double r = (p.$2 * 2.4).clamp(size.shortestSide * 0.05, size.shortestSide * 0.085) * (on || free ? 1.15 : 0.95);
        final Paint paint = Paint()..isAntiAlias = true;
        canvas
          ..drawCircle(p.$1, r, paint..color = const Color(0xFF141B45))
          ..drawCircle(p.$1, r * 0.91, paint..color = on || free ? const Color(0xFFFFC531) : Colors.white)
          ..drawCircle(p.$1, r * (on || free ? 0.72 : 0.78), paint..color = j.closed == a && j.revealT != null ? const Color(0xFF8A92B5) : discColors[j.stations[a]]!);
        if (free) {
          final Path tick = Path()
            ..moveTo(p.$1.dx - r * 0.38, p.$1.dy + r * 0.04)
            ..lineTo(p.$1.dx - r * 0.1, p.$1.dy + r * 0.32)
            ..lineTo(p.$1.dx + r * 0.4, p.$1.dy - r * 0.28);
          paint
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round;
          canvas
            ..drawPath(tick, paint..color = const Color(0xFF141B45)..strokeWidth = r * 0.42)
            ..drawPath(tick, paint..color = Colors.white..strokeWidth = r * 0.24);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.view != view;
}

class _Readout extends StatelessWidget {
  const _Readout({required this.meter, required this.tick, required this.kmh, required this.left, required this.step});

  final Meter meter;
  final int tick;
  final int kmh;
  final double? left;
  final int step;

  @override
  Widget build(BuildContext context) {
    final r = meter.read();
    final String test = left == null ? '' : '\nTest $step/3, još ${left!.ceil()} s';
    return _Panel('${r.fps.toStringAsFixed(0)} FPS   $kmh km/h\nspori ${r.slow.toStringAsFixed(0)} ms   UI ${r.ui.toStringAsFixed(1)}   crtanje ${r.raster.toStringAsFixed(1)}$test');
  }
}

class _Panel extends StatelessWidget {
  const _Panel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: const Color(0xCC141B45), borderRadius: BorderRadius.circular(12)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.35, fontFeatures: [ui.FontFeature.tabularFigures()])),
  );
}

class _Button extends StatelessWidget {
  const _Button(this.label, this.onTap, {this.gold = false});

  final String label;
  final VoidCallback? onTap;
  final bool gold;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: gold ? const Color(0xFFFFC531) : const Color(0xFF2C62C9),
      foregroundColor: gold ? const Color(0xFF141B45) : Colors.white,
      minimumSize: const Size(48, 48),
    ),
    onPressed: onTap,
    child: Text(label),
  );
}
