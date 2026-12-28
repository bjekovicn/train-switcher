import '/app/junction/domain/logic/junction_level.dart';
import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The lands of Junction, one for each chapter in this order: the six worlds of the ride and four found only here
/// (Nick, 28.12.).
enum Land {
  spring(World.spring),
  summer(World.summer),
  desert(World.desert),
  autumn(World.autumn),
  winter(World.winter),
  city(World.city),
  jungle(),
  blossom(),
  volcano(),
  aurora();

  const Land([this.world]);

  /// The land of ten levels on the map; after the chapters they come again from the first one.
  factory Land.ofSection(int section) => values[section % values.length];

  /// The land of a level; the daily one changes from day to day.
  factory Land.of(JunctionLevel level) => level.daily
      ? values[int.parse(level.day!.substring(level.day!.length - 2)) % values.length]
      : Land.ofSection(level.section);

  /// The same land seen from the side in the ride, null for those that are only here.
  final World? world;

  LandColors colors(ArtPalette c) {
    final World? w = world;
    if (w == null) {
      return c.scene.lands[index - World.values.length];
    }
    final WorldColors s = w.colors(c);
    return LandColors(
      // the city stands on pavement
      ground: switch (w) {
        World.city => s.layers[1],
        World.winter => s.layers[2],
        _ => s.top,
      },
      stone: s.stone.first,
      plants: s.plants,
      // sand under blue turns grey: the coast gets the colour of the sea
      board: w == World.summer ? c.scene.coastBoard : s.board,
    );
  }
}
