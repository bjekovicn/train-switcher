import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/painting/loco_view_paint.dart';

/// A garage locomotive on a short track, animated (lights, sparks, shine, smoke). A [locked] one keeps its real look,
/// only dimmed and less colourful (Nick 6.12.).
class LocoView extends StatefulWidget {
  const LocoView({
    required this.loco,
    required this.width,
    required this.height,
    required this.scale,
    this.cars = 0,
    this.run = false,
    this.locked = false,
    this.lights,
    this.bare = false,
    this.animate = true,
    super.key,
  });

  final Locomotive loco;
  final double width;
  final double height;
  final double scale;
  final int cars;
  final bool run;
  final bool locked;
  final double? lights;
  final bool bare;

  /// False for a still picture (the leaderboard rows).
  final bool animate;

  @override
  State<LocoView> createState() => _LocoViewState();
}

class _LocoViewState extends State<LocoView> with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier(1.5);
  Ticker? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool on = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (on && _ticker == null) {
      _ticker = createTicker((d) => _t.value = 1.5 + d.inMicroseconds / 1e6)..start();
    } else if (!on && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _t.dispose();
    super.dispose();
  }

  // Locked: about half the colour and 62 % of the brightness, so the real look still shows.
  static const List<double> _dim = [
    0.351, 0.244, 0.025, 0, 0, //
    0.072, 0.523, 0.025, 0, 0, //
    0.072, 0.244, 0.304, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  Widget build(BuildContext context) {
    final Widget paint = CustomPaint(
      size: Size(widget.width, widget.height),
      painter: LocoViewPainter(
        loco: widget.loco,
        colors: context.colors,
        locoColors: context.locoColors,
        time: _t,
        scale: widget.scale,
        cars: widget.cars,
        run: widget.run,
        lights: widget.lights,
        bare: widget.bare,
      ),
    );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: widget.locked ? ColorFiltered(colorFilter: const ColorFilter.matrix(_dim), child: paint) : paint,
      ),
    );
  }
}
