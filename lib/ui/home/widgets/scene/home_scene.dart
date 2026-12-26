import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/ui/home/widgets/scene/home_scene_painter.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// Behind home: the player's train rolls through the season of the year while night slowly turns to day and back.
/// [rail] is how far from the top the line lies.
class HomeScene extends StatefulWidget {
  const HomeScene({required this.loco, required this.rail, super.key});

  final Locomotive loco;
  final double rail;

  @override
  State<HomeScene> createState() => _HomeSceneState();
}

class _HomeSceneState extends State<HomeScene> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _time = ValueNotifier(0);
  Ticker? _ticker;

  // December to February is winter, and so on
  static final World _season = switch (DateTime.now().month) {
    12 || 1 || 2 => World.winter,
    3 || 4 || 5 => World.spring,
    6 || 7 || 8 => World.summer,
    _ => World.autumn,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool on = !MediaQuery.disableAnimationsOf(context);
    if (on && _ticker == null) {
      _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6)..start();
    } else if (!on && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: HomeScenePainter(
          time: _time,
          colors: ArtPalette.of(context),
          loco: widget.loco,
          world: _season,
          rail: widget.rail,
        ),
      ),
    ),
  );
}
