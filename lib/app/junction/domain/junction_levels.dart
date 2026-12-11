import 'dart:math' as math;

import '/app/common/domain/train_color.dart';
import '/app/endless/domain/endless_config.dart';
import '/app/junction/domain/junction_level.dart';

/// The Junction levels (Nick 10.12., test app): 30 fixed levels in 3 chapters, every level with one twist and every
/// 5th a boss, then "extra lines" that never end (generated from the level number) and one daily level per date. The
/// same number or date gives the same level on every phone, without the internet.
abstract final class JunctionLevels {
  static const Map<TrainType, double> _plain = {TrainType.normal: 1};
  static const Map<TrainType, double> _duo = {TrainType.normal: 0.85, TrainType.duo: 0.15};
  static const Map<TrainType, double> _rainbow = {TrainType.normal: 0.82, TrainType.duo: 0.14, TrainType.rainbow: 0.04};
  static const Map<TrainType, double> _express = {
    TrainType.normal: 0.7,
    TrainType.fast: 0.15,
    TrainType.duo: 0.12,
    TrainType.rainbow: 0.03,
  };
  static const Map<TrainType, double> _freight = {
    TrainType.normal: 0.56,
    TrainType.fast: 0.15,
    TrainType.freight: 0.14,
    TrainType.duo: 0.12,
    TrainType.rainbow: 0.03,
  };
  static const Map<TrainType, double> _onlyExpress = {TrainType.fast: 1};

  static const Set<JunctionTwist> _color = {JunctionTwist.colorTask};
  static const Set<JunctionTwist> _flawless = {JunctionTwist.flawless};
  static const Set<JunctionTwist> _night = {JunctionTwist.night};
  static const Set<JunctionTwist> _exp = {JunctionTwist.expressOnly};
  static const Set<JunctionTwist> _three = {JunctionTwist.threeTunnels};
  static const Set<JunctionTwist> _dusk = {JunctionTwist.dusk};
  static const Set<JunctionTwist> _swap = {JunctionTwist.swap};

  /// Levels per chapter, chapters before the extra lines.
  static const int perChapter = 10;
  static const int chapters = 3;

  static const List<JunctionLevel> fixed = [
    // 1. Village line
    JunctionLevel(number: 1, chapter: 0, goal: 6, start: 0, types: _plain),
    JunctionLevel(number: 2, chapter: 0, goal: 8, start: 2, types: _plain),
    JunctionLevel(number: 3, chapter: 0, goal: 4, start: 4, types: _plain, twists: _color, color: TrainColor.red),
    JunctionLevel(number: 4, chapter: 0, goal: 10, start: 6, types: _duo),
    JunctionLevel(number: 5, chapter: 0, goal: 14, start: 8, types: _duo, rushFirst: 6, boss: true),
    JunctionLevel(number: 6, chapter: 0, goal: 6, start: 10, types: _rainbow, twists: _flawless),
    JunctionLevel(number: 7, chapter: 0, goal: 12, start: 12, types: _rainbow, twists: _swap),
    JunctionLevel(number: 8, chapter: 0, goal: 12, start: 14, types: _express),
    JunctionLevel(number: 9, chapter: 0, goal: 10, start: 14, types: _rainbow, twists: _night),
    JunctionLevel(number: 10, chapter: 0, goal: 18, start: 18, types: _express, rushFirst: 6, boss: true),
    // 2. Freight yard
    JunctionLevel(number: 11, chapter: 1, goal: 14, start: 20, types: _freight, twists: _dusk),
    JunctionLevel(number: 12, chapter: 1, goal: 12, start: 20, types: _duo, twists: _three),
    JunctionLevel(number: 13, chapter: 1, goal: 6, start: 24, types: _freight, twists: _color, color: TrainColor.blue),
    JunctionLevel(number: 14, chapter: 1, goal: 14, start: 26, types: _freight, twists: _night),
    JunctionLevel(number: 15, chapter: 1, goal: 20, start: 30, types: _freight, rushFirst: 5, boss: true),
    JunctionLevel(number: 16, chapter: 1, goal: 6, start: 30, types: _onlyExpress, twists: _exp),
    JunctionLevel(number: 17, chapter: 1, goal: 16, start: 34, types: _freight, twists: _swap),
    JunctionLevel(number: 18, chapter: 1, goal: 10, start: 38, types: _freight, twists: _flawless),
    JunctionLevel(
      number: 19,
      chapter: 1,
      goal: 7,
      start: 40,
      types: _freight,
      twists: _color,
      color: TrainColor.green,
      rushFirst: 8,
    ),
    JunctionLevel(
      number: 20,
      chapter: 1,
      goal: 25,
      start: 46,
      types: _freight,
      rushFirst: 4,
      boss: true,
      twists: _swap,
    ),
    // 3. Big city (8 stations)
    JunctionLevel(number: 21, chapter: 2, goal: 10, start: 35, types: _rainbow, map: 'Y8', twists: _swap),
    JunctionLevel(number: 22, chapter: 2, goal: 12, start: 38, types: _express, map: 'Y8', twists: _dusk),
    JunctionLevel(
      number: 23,
      chapter: 2,
      goal: 4,
      start: 40,
      types: _express,
      map: 'Y8',
      twists: _color,
      color: TrainColor.pink,
    ),
    JunctionLevel(number: 24, chapter: 2, goal: 12, start: 44, types: _express, map: 'Y8', twists: _night),
    JunctionLevel(number: 25, chapter: 2, goal: 16, start: 47, types: _freight, map: 'Y8', rushFirst: 7, boss: true),
    JunctionLevel(number: 26, chapter: 2, goal: 12, start: 50, types: _freight, map: 'Y8', twists: _three),
    JunctionLevel(number: 27, chapter: 2, goal: 8, start: 52, types: _freight, map: 'Y8', twists: _flawless),
    JunctionLevel(number: 28, chapter: 2, goal: 6, start: 54, types: _onlyExpress, map: 'Y8', twists: _exp),
    JunctionLevel(
      number: 29,
      chapter: 2,
      goal: 16,
      start: 58,
      types: _freight,
      map: 'Y8',
      twists: _night,
      rushFirst: 6,
    ),
    JunctionLevel(
      number: 30,
      chapter: 2,
      goal: 24,
      start: 64,
      types: _freight,
      map: 'Y8',
      rushFirst: 5,
      boss: true,
      twists: _swap,
    ),
  ];

  static const List<TrainColor> _colors4 = [TrainColor.red, TrainColor.yellow, TrainColor.blue, TrainColor.green];
  static const List<TrainColor> _colors8 = [
    TrainColor.red,
    TrainColor.white,
    TrainColor.yellow,
    TrainColor.pink,
    TrainColor.blue,
    TrainColor.orange,
    TrainColor.green,
    TrainColor.black,
  ];

  // null = a plain level; night and plain come a bit more often
  static const List<JunctionTwist?> _twistDraw = [
    null,
    JunctionTwist.colorTask,
    JunctionTwist.night,
    JunctionTwist.flawless,
    JunctionTwist.threeTunnels,
    JunctionTwist.expressOnly,
    JunctionTwist.dusk,
    JunctionTwist.swap,
    JunctionTwist.night,
  ];

  /// Level [number] (1, 2, 3 ...): fixed up to 30, generated after that.
  static JunctionLevel byNumber(int number) =>
      number <= fixed.length ? fixed[number - 1] : _generated(number, 7919 * number, chapters);

  /// The daily level for [day] (`2026-12-10`), the same on every phone.
  static JunctionLevel daily(String day) {
    final int seed = day.split('-').fold(0, (a, x) => a * 100 + (int.tryParse(x) ?? 0));
    final JunctionLevel g = _generated(fixed.length + 1 + seed % 37, seed, chapters);
    return JunctionLevel(
      number: 0,
      chapter: g.chapter,
      goal: g.goal,
      start: g.start,
      types: g.types,
      map: g.map,
      rushFirst: g.rushFirst,
      twists: g.twists,
      color: g.color,
      day: day,
    );
  }

  // Extra lines: 5 levels on 4 stations, then 5 on 8, each a bit faster up to the endless curve's late part; the twist,
  // its colour and the goal come from the seed.
  static JunctionLevel _generated(int number, int seed, int chapter) {
    final math.Random r = math.Random(seed);
    final int k = number - fixed.length;
    final String map = ((k - 1) ~/ 5).isOdd ? 'Y8' : 'Y';
    final int start = math.min(80, 40 + k * 2);
    final bool boss = number % 5 == 0;
    final JunctionTwist? tw = _twistDraw[r.nextInt(_twistDraw.length)];
    final int goal = 14 + r.nextInt(6);
    if (boss) {
      return JunctionLevel(
        number: number,
        chapter: chapter,
        goal: 22,
        start: start,
        types: _freight,
        map: map,
        rushFirst: 5,
        twists: r.nextBool() ? _night : const {},
        boss: true,
      );
    }
    return switch (tw) {
      JunctionTwist.colorTask => JunctionLevel(
        number: number,
        chapter: chapter,
        goal: map == 'Y8' ? 4 : 6,
        start: start,
        types: _freight,
        map: map,
        twists: _color,
        color: (map == 'Y8' ? _colors8 : _colors4)[r.nextInt(map == 'Y8' ? 8 : 4)],
      ),
      JunctionTwist.flawless => JunctionLevel(
        number: number,
        chapter: chapter,
        goal: 8,
        start: start,
        types: _freight,
        map: map,
        twists: _flawless,
      ),
      JunctionTwist.expressOnly => JunctionLevel(
        number: number,
        chapter: chapter,
        goal: 6,
        start: start,
        types: _onlyExpress,
        map: map,
        twists: _exp,
      ),
      JunctionTwist.night => JunctionLevel(
        number: number,
        chapter: chapter,
        goal: goal,
        start: start,
        types: _freight,
        map: map,
        twists: _night,
        rushFirst: r.nextDouble() < 0.4 ? 6 : null,
      ),
      JunctionTwist.threeTunnels || JunctionTwist.dusk || JunctionTwist.swap => JunctionLevel(
        number: number,
        chapter: chapter,
        goal: goal,
        start: start,
        types: _freight,
        map: map,
        twists: {tw!},
      ),
      null => JunctionLevel(number: number, chapter: chapter, goal: goal, start: start, types: _freight, map: map),
    };
  }
}
