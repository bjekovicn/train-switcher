import '/app/junction/domain/logic/junction_level.dart';
import '/ui/shared/widgets/painting/side/world.dart';

/// The world that tints a level's board: one for each chapter, changing from level to level after them.
extension ChapterWorld on JunctionLevel {
  World get world => switch (chapter) {
    0 when !daily => World.spring,
    1 when !daily => World.autumn,
    2 when !daily => World.city,
    _ => World.values[(daily ? int.parse(day!.substring(day!.length - 2)) : number) % World.values.length],
  };
}
