import '/app/endless/domain/logic/endless_config.dart';
import '/app/junction/domain/logic/junction_maps.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/ride/domain/entities/gift_kind.dart';

/// What makes a Junction level different from the one before (usually one; bosses and late levels mix them).
enum JunctionTwist {
  /// Only trains of [JunctionLevel.color] count toward the goal.
  colorTask,

  /// The map is dark; trains carry their own light, stations and levers glow a little.
  night,

  /// Only express trains.
  expressOnly,

  /// Both side tunnels send trains for the whole level.
  threeTunnels,

  /// Day turns to night for a while, then back to day.
  dusk,

  /// The goal is the same number of trains for every station ([JunctionLevel.each]).
  everyStation,

  /// Now and then a golden train leaves: faster, and worth [JunctionLevel.goldWorth] trains.
  gold,

  /// The wind turns a switch by itself now and then, announced, and only when there is time to turn it back.
  wind,

  /// Switches freeze: the first tap breaks the ice, the second one turns the switch.
  ice,

  /// Now and then two stations trade colours: announced, the two blink, no new train leaves until the track is
  /// empty, and only then do they swap, so a train never finds its station changed under it.
  swap,
}

/// One Junction level: deliver [goal] trains with one life (Nick 11.12.: one mistake ends the level). The endless difficulty curve starts at
/// [start] delivered trains. Levels 1–100 are fixed, the ones after that are generated from the number, and the daily
/// level from the date, so every player gets the same level.
class JunctionLevel {
  const JunctionLevel({
    required this.number,
    required this.goal,
    required this.start,
    required this.types,
    this.map = 'Y',
    this.rushFirst,
    this.twists = const {},
    this.color,
    this.boss = false,
    this.intro = false,
    this.day,
  });

  /// 1, 2, 3 ...; 0 for the daily level.
  final int number;

  final int goal;
  final int start;

  /// One of the mixes of TrainMix.
  final Map<TrainType, double> types;

  /// A map of JunctionMaps.
  final String map;

  /// The first rush after this many trains (then every 4 more); null = no rush.
  final int? rushFirst;
  final Set<JunctionTwist> twists;

  /// The colour of a colour task.
  final TrainColor? color;

  /// Every 5th level: longer, with rush tunnels, two gifts.
  final bool boss;

  /// The first level on a new kind of map: it starts a lot slower.
  final bool intro;

  /// The date of a daily level (`2026-12-10`), null for a numbered one.
  final String? day;

  bool get daily => day != null;
  int get index => number - 1;
  bool has(JunctionTwist t) => twists.contains(t);
  int get lives => 1;

  /// How many trains a golden one counts for.
  static const int goldWorth = 3;

  /// Levels per chapter, and chapters before the extra lines.
  static const int perChapter = 10;
  static const int chapters = 10;

  /// 0–9 for the ten chapters, 10 for the extra lines after level 100 and the daily level.
  int get chapter => daily || index >= perChapter * chapters ? chapters : index ~/ perChapter;

  /// The place of the ten levels around it on the map: 0 for 1–10, and on over the extra lines.
  int get section => index ~/ perChapter;

  /// Trains that every station needs (only with [JunctionTwist.everyStation]).
  int get each => goal ~/ JunctionMaps.colors(map).length;

  /// How dark it is at game time [t] (0 day, 1 night). Only the look: the rules stay the same.
  double nightAt(double t) {
    if (has(JunctionTwist.night)) {
      return 1;
    }
    if (!has(JunctionTwist.dusk) || t < 12) {
      return 0;
    }
    // 12 s day, then: 3 s dusk, 10 s night, 3 s dawn, 10 s day ...
    final double c = (t - 12) % 26;
    return c >= 16 ? 0 : (c < 3 ? c / 3 : (c < 13 ? 1 : 1 - (c - 13) / 3));
  }

  /// The gifts for the first clear: one stash item, two for a boss or the daily level. No rocket, like the daily
  /// reward (it scores too much for a fair leaderboard).
  List<GiftKind> get gifts {
    const List<GiftKind> kinds = [GiftKind.shield, GiftKind.magnet, GiftKind.car];
    final int i = daily ? day.hashCode.abs() : index;
    return [kinds[i % 3], if (boss || daily) kinds[(i + 1) % 3]];
  }
}
