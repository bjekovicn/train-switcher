import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';
import '/ui/junction/widgets/menu/map/chapter_goal.dart';
import '/ui/junction/widgets/menu/map/chapter_sign.dart';
import '/ui/junction/widgets/menu/map/level_stop.dart';
import '/ui/junction/widgets/menu/map/land/map_land_painter.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/junction/widgets/menu/map/map_train.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/extensions/junction_texts.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// Ten levels of the map: a chapter, or ten of the extra lines ([index] 10 and up), each in its own world.
class MapSection extends StatelessWidget {
  const MapSection({required this.index, required this.state, required this.onPlay, super.key});

  final int index;
  final JunctionMenuState state;
  final ValueChanged<JunctionLevel> onPlay;

  @override
  Widget build(BuildContext context) {
    final int first = index * MapLayout.stops.length + 1;
    final int next = state.next.number;
    final int at = next - first;
    final bool here = at >= 0 && at < MapLayout.stops.length;
    // in a test build nothing is locked; the train and the white rails still show the real progress
    final bool open = JunctionLevels.allOpen;
    final Locomotive? loco = Locomotive.ofChapter(index);
    final int chapter = index < JunctionLevels.chapters ? index : JunctionLevels.chapters;
    int stars = 0;
    for (int i = 0; i < MapLayout.stops.length; i++) {
      stars += state.stars[first + i] ?? 0;
    }
    return SizedBox(
      width: MapLayout.width,
      height: MapLayout.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: MapLandPainter(
                  colors: ArtPalette.of(context),
                  land: Land.ofSection(index),
                  index: index,
                  done: (at + 1).clamp(0, MapLayout.legs.length),
                  locked: at < 0 && !open,
                ),
              ),
            ),
          ),
          Positioned.fill(child: MapTrain(at: here ? at : null)),
          Positioned.fromRect(
            rect: MapLayout.sign,
            child: ChapterSign(name: context.l10n.junctionChapter(chapter), stars: stars, locked: at < 0 && !open),
          ),
          Positioned.fromRect(
            rect: MapLayout.goal,
            child: ChapterGoal(
              loco: loco,
              extra: index >= JunctionLevels.chapters,
              owned: loco != null && state.owned.contains(loco),
            ),
          ),
          for (final (int i, Offset stop) in MapLayout.stops.indexed)
            Positioned(
              left: stop.dx - LevelStop.width / 2,
              top: stop.dy - LevelStop.middle,
              child: LevelStop(
                level: JunctionLevels.byNumber(first + i),
                stars: state.stars[first + i],
                isNext: i == at,
                locked: i > at && !open,
                onTap: () => onPlay(JunctionLevels.byNumber(first + i)),
              ),
            ),
        ],
      ),
    );
  }
}
