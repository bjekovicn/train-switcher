import '/app/junction/domain/logic/junction_level.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/ui/shared/extensions/game_texts.dart';

/// The words of a Junction level: its title, its task and the short tag on its tile.
extension JunctionTexts on AppLocalizations {
  String junctionLevelTitle(JunctionLevel l) => l.daily ? junctionDaily : junctionLevel(l.number);

  /// What pops up at the start: the level and its surprise.
  String junctionOpening(JunctionLevel l) =>
      l.twists.isEmpty ? junctionLevelTitle(l) : '${junctionLevelTitle(l)} · ${_tags(l).join(' + ')}';

  /// The line under the counter during a level, short enough for its place: the counter already says how many trains.
  String junctionHint(JunctionLevel l) => l.twists.isEmpty && !l.boss
      ? junctionGoal(l.goal)
      : [
          if (l.boss) junctionBoss,
          if (l.twists.length > 1)
            ..._tags(l)
          else ...[
            if (l.color case final c?) junctionGoalColor(l.goal, colorName(c)),
            if (l.has(JunctionTwist.everyStation)) junctionGoalEach(l.each),
            for (final JunctionTwist t in l.twists) ?_twist(t),
          ],
        ].join(' · ');

  /// "Boss level · Deliver 16 trains · at night".
  String junctionTask(JunctionLevel l) {
    return [
      if (l.boss) junctionBoss,
      if (l.color case final c?)
        junctionGoalColor(l.goal, colorName(c))
      else if (l.has(JunctionTwist.everyStation))
        junctionGoalEach(l.each)
      else
        junctionGoal(l.goal),
      for (final JunctionTwist t in l.twists) ?_twist(t),
    ].join(' · ');
  }

  String junctionTag(JunctionLevel l) =>
      l.boss ? junctionBoss : (l.twists.isEmpty ? junctionTagTrains(l.goal) : _tags(l).first);

  // null: the goal already says it
  String? _twist(JunctionTwist t) => switch (t) {
    JunctionTwist.colorTask || JunctionTwist.everyStation => null,
    JunctionTwist.night => junctionTwistNight,
    JunctionTwist.expressOnly => junctionTwistExpress,
    JunctionTwist.threeTunnels => junctionTwistThree,
    JunctionTwist.dusk => junctionTwistDusk,
    JunctionTwist.gold => junctionTwistGold,
    JunctionTwist.wind => junctionTwistWind,
    JunctionTwist.ice => junctionTwistIce,
    JunctionTwist.swap => junctionTwistSwap,
  };

  List<String> _tags(JunctionLevel l) => [
    for (final JunctionTwist t in l.twists)
      switch (t) {
        JunctionTwist.colorTask => junctionTagColor(l.goal, colorName(l.color!)),
        JunctionTwist.everyStation => junctionTagEach,
        JunctionTwist.night => junctionTagNight,
        JunctionTwist.expressOnly => junctionTagExpress,
        JunctionTwist.threeTunnels => junctionTagThree,
        JunctionTwist.dusk => junctionTagDusk,
        JunctionTwist.gold => junctionTagGold,
        JunctionTwist.wind => junctionTagWind,
        JunctionTwist.ice => junctionTagIce,
        JunctionTwist.swap => junctionTagSwap,
      },
  ];

  /// The name of a chapter (0 is the first), or of the extra lines.
  String junctionChapter(int index) => switch (index) {
    0 => junctionChapter1,
    1 => junctionChapterCoast,
    2 => junctionChapterDesert,
    3 => junctionChapter2,
    4 => junctionChapterSnow,
    5 => junctionChapter3,
    6 => junctionChapterJungle,
    7 => junctionChapterBlossom,
    8 => junctionChapterVolcano,
    9 => junctionChapterLights,
    _ => junctionExtra,
  };
}
