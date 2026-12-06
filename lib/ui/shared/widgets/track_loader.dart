import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/painting/track_loader_painter.dart';

/// The loading indicator: a plain little train running round an oval track (Nick 6.12.: simple trains on a track,
/// not the garage locomotives).
class TrackLoader extends StatefulWidget {
  const TrackLoader({super.key});

  @override
  State<TrackLoader> createState() => _TrackLoaderState();
}

class _TrackLoaderState extends State<TrackLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loading,
      liveRegion: true,
      child: SizedBox(
        width: 150,
        height: 70,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: TrackLoaderPainter(
              t: _c.value,
              rail: context.colors.rail,
              sleeper: context.colors.sleeper,
              loco: context.colors.accent,
              cars: [context.colors.trainRed, context.colors.trainBlue],
              window: context.colors.text,
            ),
          ),
        ),
      ),
    );
  }
}
