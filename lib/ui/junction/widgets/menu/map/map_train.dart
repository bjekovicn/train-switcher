import 'package:material_ui/material_ui.dart';

import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/junction/widgets/menu/map/land/map_train_painter.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// The train that waits before the next level (stop [at] of its section, null when it is in another one) and rolls on
/// when a level is cleared; the next level glows softly.
class MapTrain extends StatefulWidget {
  const MapTrain({required this.at, super.key});

  final int? at;

  @override
  State<MapTrain> createState() => _MapTrainState();
}

class _MapTrainState extends State<MapTrain> with TickerProviderStateMixin {
  late final AnimationController _roll = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: 1,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  bool get _still => MediaQuery.disableAnimationsOf(context);

  void _glow() {
    if (widget.at != null && !_still) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
    } else {
      _pulse.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _glow();
  }

  @override
  void didUpdateWidget(MapTrain old) {
    super.didUpdateWidget(old);
    if (old.at != widget.at) {
      _glow();
      if (widget.at != null && !_still) {
        _roll.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _roll.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int? at = widget.at;
    return at == null
        ? const SizedBox.shrink()
        : IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                size: const Size(MapLayout.width, MapLayout.height),
                painter: MapTrainPainter(colors: ArtPalette.of(context), at: at, roll: _roll, pulse: _pulse),
              ),
            ),
          );
  }
}
