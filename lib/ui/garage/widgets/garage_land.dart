import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/loco_view.dart';

/// A locomotive on a track across a summer land, as wide and high as the space it gets: the stage and the cards of
/// the garage. A light sky behind it shows a dark locomotive as well as a pale one. A [locked] one stands in the shade.
class GarageLand extends StatelessWidget {
  const GarageLand({
    required this.loco,
    required this.scale,
    this.cars = 0,
    this.run = false,
    this.locked = false,
    super.key,
  });

  final Locomotive loco;
  final double scale;
  final int cars;
  final bool run;
  final bool locked;

  /// How far under the middle the ground begins, for a [scale] of 1 (just under the rail).
  static const double _ground = 13.5;

  @override
  Widget build(BuildContext context) {
    final List<Color> sky = context.scenePalette.worlds.first.day;
    final Color ground = context.scenePalette.worlds.first.top;
    return LayoutBuilder(
      builder: (context, box) {
        final double horizon = (0.5 + _ground * scale / box.maxHeight).clamp(0.0, 1.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [sky[0], sky[1], sky[2], ground, ground],
              stops: [0, horizon * 0.6, horizon, horizon, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: locked ? context.colors.background.withValues(alpha: 0.6) : null),
            child: LocoView(
              loco: loco,
              width: box.maxWidth,
              height: box.maxHeight,
              scale: scale,
              cars: cars,
              run: run,
              locked: locked,
              animate: run,
            ),
          ),
        );
      },
    );
  }
}
