import 'package:material_ui/material_ui.dart';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/junction/widgets/menu/map/land/map_land_paint.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/shared/widgets/painting/board/board_place_paint.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/land/land_paint.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// The land under one section of the map (or under its end when [end]), with the line up to where the player is.
class MapLandPainter extends CustomPainter {
  const MapLandPainter({
    required this.colors,
    required this.land,
    required this.index,
    required this.done,
    required this.locked,
    this.end = false,
  });

  final ArtPalette colors;
  final Land land;
  final int index;

  /// Legs of the line that are open, 0 to 11.
  final int done;

  /// Nobody has been here yet: it lies in the dark.
  final bool locked;
  final bool end;

  @override
  void paint(Canvas canvas, Size size) {
    paintMapLand(canvas, colors, land, size.height, index * 100);
    if (!end) {
      paintMapLine(canvas, colors, MapLayout.legs, done);
      for (final (int i, Offset at) in MapLayout.houses.indexed) {
        paintLandBuilding(canvas, colors, land, at, i);
      }
      for (final (Offset at, int kind) in MapLayout.plants(index)) {
        paintLandPlant(canvas, colors, land, at, kind);
      }
    }
    if (locked) {
      canvas.drawRect(
        Rect.fromLTRB(-mapOverscan, 0, size.width + mapOverscan, size.height + 1),
        Paint()..color = colors.ink.withValues(alpha: 0.55),
      );
    }
    if (!end) {
      paintMapMountains(canvas, colors, MapLayout.mountainFoot);
    }
    if (index > 0) {
      paintMapMountains(canvas, colors, size.height + MapLayout.mountainFoot);
    } else {
      paintBoardStation(canvas, colors, TrainColor.red, Offset(MapLayout.gateX, size.height - 30), 1);
    }
  }

  @override
  bool shouldRepaint(MapLandPainter old) =>
      old.done != done || old.locked != locked || old.land != land || old.index != index || old.colors != colors;
}
