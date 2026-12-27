import 'dart:ui';

import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/decor/litter_paint.dart';
import '/ui/shared/widgets/painting/side/decor/snow_paint.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// What lies on the roofs of the train and of the stations.
enum RoofCover {
  petals,
  leaves,
  snow;

  /// What lies on the roofs of [world]; nothing in summer, in the desert and in the city.
  static RoofCover? of(World world) => switch (world) {
    World.spring => petals,
    World.autumn => leaves,
    World.winter => snow,
    World.summer || World.desert || World.city => null,
  };

  void paint(Canvas canvas, ArtPalette c, RoofLine roof) => switch (this) {
    petals => paintRoofPetals(canvas, c, roof),
    leaves => paintRoofLeaves(canvas, c, roof),
    snow => paintRoofSnow(canvas, c, roof),
  };
}
