import 'dart:math' as math;

import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_level_list.dart';
import '/app/junction/domain/logic/junction_maps.dart';
import '/app/junction/domain/logic/train_mix.dart';
import '/app/railway/domain/entities/train_color.dart';

/// The Junction levels: 100 fixed ones in 10 chapters, then "extra lines" that never end (generated from the level
/// number) and one daily level per date. The same number or date gives the same level on every phone, without the
/// internet.
abstract final class JunctionLevels {
  static const int perChapter = JunctionLevel.perChapter;
  static const int chapters = JunctionLevel.chapters;
  static const List<JunctionLevel> fixed = junctionLevelList;

  /// Every level can be played in any order (Nick 28.12.: to test them at random). Only in a build whose version name
  /// ends in `-test`; a normal version, so also production, unlocks them one after another.
  static final bool allOpen = const String.fromEnvironment('FLUTTER_BUILD_NAME').endsWith('-test');

  // Twists that can stand alone in a generated level (null = a plain one), and those that can join another.
  static const List<JunctionTwist?> _draw = [null, ...JunctionTwist.values];
  static const List<JunctionTwist> _second = [
    JunctionTwist.night,
    JunctionTwist.dusk,
    JunctionTwist.gold,
    JunctionTwist.wind,
    JunctionTwist.ice,
    JunctionTwist.swap,
  ];

  /// Level [number] (1, 2, 3 ...): fixed up to 100, generated after that.
  static JunctionLevel byNumber(int number) =>
      number <= fixed.length ? fixed[number - 1] : _generated(number, 7919 * number);

  /// The daily level for [day] (`2026-12-10`), the same on every phone.
  static JunctionLevel daily(String day) {
    final int seed = day.split('-').fold(0, (a, x) => a * 100 + (int.tryParse(x) ?? 0));
    // for everybody, also who has just started: like the levels of the middle chapters
    return _generated(0, seed, start: 24 + seed % 24, day: day);
  }

  // The map, the twists, the colour and the goal come from the seed; the later the level, the faster it is.
  static JunctionLevel _generated(int number, int seed, {int? start, String? day}) {
    final math.Random r = math.Random(seed);
    final List<String> maps = JunctionMaps.all.keys.where((m) => m != 'Y3').toList();
    final bool boss = day == null && number % 5 == 0;
    final JunctionTwist? first = boss ? _second[r.nextInt(_second.length)] : _draw[r.nextInt(_draw.length)];
    if (first == JunctionTwist.threeTunnels) {
      maps.removeWhere((m) => !JunctionMaps.withSideTunnels.contains(m));
    }
    if (first == JunctionTwist.expressOnly) {
      maps.removeWhere((m) => !JunctionMaps.forExpress.contains(m));
    }
    final String map = maps[r.nextInt(maps.length)];
    final List<TrainColor> colors = JunctionMaps.colors(map);
    final Set<JunctionTwist> twists = {?first};
    if (boss || (_second.contains(first) && r.nextDouble() < 0.5)) {
      final JunctionTwist second = _second[r.nextInt(_second.length)];
      // night is dark all the time: dusk has nothing to add
      final bool both = {...twists, second}.containsAll(const [JunctionTwist.night, JunctionTwist.dusk]);
      if (!both) {
        twists.add(second);
      }
    }
    final int few = colors.length > 5 ? 3 : (colors.length == 5 ? 4 : 5);
    final int goal = switch (first) {
      _ when boss => 22,
      JunctionTwist.colorTask => few,
      JunctionTwist.expressOnly => 7,
      JunctionTwist.everyStation => colors.length > 5 ? colors.length : colors.length * 2,
      _ => 14 + r.nextInt(6),
    };
    return JunctionLevel(
      number: number,
      goal: goal + (twists.contains(JunctionTwist.gold) ? 5 : 0),
      start: start ?? math.min(88, 56 + (number - fixed.length)),
      types: first == JunctionTwist.expressOnly
          ? TrainMix.onlyExpress
          : const [TrainMix.freight, TrainMix.freight, TrainMix.heavy, TrainMix.party][r.nextInt(4)],
      map: map,
      rushFirst: JunctionMaps.withSideTunnels.contains(map) && (boss || r.nextDouble() < 0.25) ? 6 : null,
      twists: twists,
      color: first == JunctionTwist.colorTask ? colors[r.nextInt(colors.length)] : null,
      boss: boss,
      day: day,
    );
  }
}
