import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Calls [onTick] every frame with the time since the last frame and the wall clock (seconds),
/// pauses the game when the app goes to the background, and repaints [child] painters through
/// [repaint].
class GameLoop extends StatefulWidget {
  const GameLoop({
    required this.onTick,
    required this.onBackground,
    required this.repaint,
    required this.child,
    super.key,
  });

  final void Function(double dt, double now) onTick;
  final VoidCallback onBackground;
  final ValueNotifier<int> repaint;
  final Widget child;

  @override
  State<GameLoop> createState() => _GameLoopState();
}

class _GameLoopState extends State<GameLoop> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker((elapsed) {
      final double dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
      _last = elapsed;
      widget.onTick(dt, elapsed.inMicroseconds / 1e6);
      widget.repaint.value++;
    })..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      widget.onBackground();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
