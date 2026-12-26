import '/core/theme/scene_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// The worlds a train rides through, in their order: a new one waits behind every tunnel.
enum World {
  spring,
  summer,
  desert,
  autumn,
  winter,
  city;

  World get next => values[(index + 1) % values.length];

  WorldColors colors(ArtPalette c) => c.scene.worlds[index];
}
