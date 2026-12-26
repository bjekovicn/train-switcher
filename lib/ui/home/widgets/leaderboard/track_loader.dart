import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/leaderboard/junction_loader_painter.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// The loading indicator: a little junction that a plain train with three cars rushes through, taking the other
/// track on each pass (Nick 8.12., as in the web prototype's menu).
class TrackLoader extends StatefulWidget {
  const TrackLoader({super.key});

  @override
  State<TrackLoader> createState() => _TrackLoaderState();
}

class _TrackLoaderState extends State<TrackLoader> with SingleTickerProviderStateMixin {
  // two passes, one on each track
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (2000 * JunctionLoaderPainter.lap / JunctionLoaderPainter.speed).round()),
  )..repeat();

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
        width: 260,
        height: 100,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: JunctionLoaderPainter(
              t: _c.value * 2 * JunctionLoaderPainter.lap / JunctionLoaderPainter.speed,
              colors: ArtPalette.of(context),
            ),
          ),
        ),
      ),
    );
  }
}
