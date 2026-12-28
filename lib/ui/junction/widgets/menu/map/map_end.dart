import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate.dart';
import '/ui/junction/widgets/menu/map/land/map_land_painter.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/junction/widgets/menu/map/land/section_world.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// The top of the map, behind the last mountains: the extra lines wait here until level 30 is cleared; after that a
/// note that they never end.
class MapEnd extends StatelessWidget {
  const MapEnd({required this.index, required this.extraOpen, super.key});

  /// The number of sections under it.
  final int index;
  final bool extraOpen;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: MapLayout.width,
    height: MapLayout.endHeight,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: MapLandPainter(
                colors: ArtPalette.of(context),
                world: sectionWorld(index),
                index: index,
                done: 0,
                locked: true,
                end: true,
              ),
            ),
          ),
        ),
        Positioned(
          left: 60,
          right: 60,
          bottom: 60,
          height: 62,
          child: CommonPlate(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  extraOpen ? Icons.all_inclusive_rounded : Icons.lock_rounded,
                  color: extraOpen ? context.colors.accent : context.colors.textMuted,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.junctionExtra, style: context.textTheme.titleMedium),
                        Text(
                          extraOpen ? context.l10n.junctionExtraNote : context.l10n.junctionExtraLocked,
                          style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
