import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/core/theme/app_theme.dart';
import '/ui/ride/widgets/scene/ride_painter.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/shared/widgets/painting/scene/light_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

const double dt = 1 / 60;
// seconds into the ride, darkness mode, slow motion forced
const List<(String, double, int)> runs = [
  ('warmup', 10, 0),
  ('day t=15', 15, 0),
  ('day t=35', 35, 0),
  ('day t=60', 60, 0),
  ('dusk t=74 multiply', 74, 0),
  ('night t=90 multiply', 90, 0),
  ('night t=90 modulate', 90, 1),
  ('night t=90 small image', 90, 3),
  ('night t=90 no darkness', 90, 2),
  ('night t=90 multiply again', 90, 0),
  ('day t=160', 160, 0),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(MaterialApp(theme: AppTheme.dark, home: const Bench()));
}

class Bench extends StatefulWidget {
  const Bench({super.key});

  @override
  State<Bench> createState() => _BenchState();
}

class _BenchState extends State<Bench> with SingleTickerProviderStateMixin {
  final ValueNotifier<int> frame = ValueNotifier(0);
  final List<FrameTiming> all = [];
  int run = -1;
  Duration since = Duration.zero;
  late RideGame game;
  late RideScene scene;
  late final Ticker ticker = createTicker(tick);
  double update = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (run < 0) {
      SchedulerBinding.instance.addTimingsCallback(all.addAll);
      next(Duration.zero);
      ticker.start();
    }
  }

  void step() {
    game.update(dt);
    game.events.clear();
    scene.update(dt, game, colors: ArtPalette.of(context), loco: Locomotive.classic, served: const {}, hurtAt: null);
  }

  void next(Duration now) {
    run++;
    since = now;
    if (run >= runs.length) {
      ticker.stop();
      // ignore: avoid_print
      print('BENCH done');
      return;
    }
    benchDark = runs[run].$3;
    game = RideGame(seed: 5, autopilot: true);
    scene = RideScene();
    while (game.time < runs[run].$2) {
      step();
    }
    all.clear();
  }

  void tick(Duration now) {
    final Stopwatch w = Stopwatch()..start();
    step();
    update += w.elapsedMicroseconds / 1000;
    frame.value++;
    if (now - since > const Duration(seconds: 6)) {
      final List<FrameTiming> f = all.skip(5).toList();
      double avg(Duration Function(FrameTiming) of) =>
          f.fold(0.0, (a, x) => a + of(x).inMicroseconds) / f.length / 1000;
      final List<int> r = [for (final x in f) x.rasterDuration.inMicroseconds]..sort();
      // ignore: avoid_print
      print(
        'BENCH ${runs[run].$1}: frames=${f.length} fps=${(f.length / 6).toStringAsFixed(1)} '
        'build=${avg((x) => x.buildDuration).toStringAsFixed(2)} '
        'raster=${avg((x) => x.rasterDuration).toStringAsFixed(2)} '
        'median=${(r[r.length ~/ 2] / 1000).toStringAsFixed(2)} world=${scene.world.name} light=${scene.light.toStringAsFixed(2)}',
      );
      update = 0;
      next(now);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final double k = box.maxHeight / 400;
      final Size size = Size(box.maxWidth / k, 400);
      return FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: RidePainter(
                game: game,
                scene: scene,
                colors: ArtPalette.of(context),
                loco: Locomotive.classic,
                view: Offset.zero & size,
                top: 0,
                scoreStyle: const TextStyle(fontSize: 16),
                words: (extraCar: 'a', extraLife: 'b', trap: 'c', shield: 'd'),
                repaint: frame,
              ),
            ),
          ),
        ),
      );
    },
  );
}
