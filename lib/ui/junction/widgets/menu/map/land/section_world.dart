import '/ui/shared/widgets/painting/side/world.dart';

/// The land of section [index] of the map: the worlds of the three chapters (as on their boards), then for the extra
/// lines the other worlds first.
World sectionWorld(int index) => const [
  World.spring,
  World.autumn,
  World.city,
  World.summer,
  World.winter,
  World.desert,
][index % World.values.length];
