import '/app/common/domain/train_color.dart';
import '/app/endless/domain/endless_config.dart';
import '/app/ride/domain/ride_event.dart';

/// What makes a Junction level different from the one before (one per level, never more than two).
enum JunctionTwist {
  /// Only trains of [JunctionLevel.color] count toward the goal.
  colorTask,

  /// One life.
  flawless,

  /// The map is dark; trains carry their own light, stations and levers glow a little.
  night,

  /// Only express trains.
  expressOnly,

  /// Both side tunnels send trains for the whole level.
  threeTunnels,

  /// Day turns to night for a while, then back to day.
  dusk,

  /// Now and then two stations trade colours: announced, the two blink, no new train leaves until the track is
  /// empty, and only then do they swap, so a train never finds its station changed under it.
  swap,
}

/// One Junction level: deliver [goal] trains with 3 lives (1 when flawless). The endless difficulty curve starts at
/// [start] delivered trains. Levels 1–30 are fixed, the ones after that are generated from the number, and the daily
/// level from the date, so every player gets the same level.
class JunctionLevel {
  const JunctionLevel({
    required this.number,
    required this.chapter,
    required this.goal,
    required this.start,
    required this.types,
    this.map = 'Y',
    this.rushFirst,
    this.twists = const {},
    this.color,
    this.boss = false,
    this.day,
  });

  /// 1, 2, 3 ...; 0 for the daily level.
  final int number;

  /// 0–2 for the three chapters, 3 for the extra lines after level 30.
  final int chapter;
  final int goal;
  final int start;
  final Map<TrainType, double> types;

  /// 'Y' (4 stations) or 'Y8' (8 stations).
  final String map;

  /// The first rush after this many trains (then every 4 more); null = no rush.
  final int? rushFirst;
  final Set<JunctionTwist> twists;

  /// The colour of a colour task.
  final TrainColor? color;

  /// Every 5th level: longer, with rush tunnels, two gifts.
  final bool boss;

  /// The date of a daily level (`2026-12-10`), null for a numbered one.
  final String? day;

  bool get daily => day != null;
  int get index => number - 1;
  bool has(JunctionTwist t) => twists.contains(t);
  int get lives => has(JunctionTwist.flawless) ? 1 : 3;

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
