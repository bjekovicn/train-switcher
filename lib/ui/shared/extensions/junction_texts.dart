import '/app/junction/domain/junction_level.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/ui/shared/extensions/game_texts.dart';

/// The words of a Junction level: its title, its task and the short tag on its tile.
extension JunctionTexts on AppLocalizations {
  String junctionLevelTitle(JunctionLevel l) => l.daily ? junctionDaily : junctionLevel(l.number);

  /// "Boss level · Deliver 16 trains · at night".
  String junctionTask(JunctionLevel l) {
    return [
      if (l.boss) junctionBoss,
      if (l.color case final c?) junctionGoalColor(l.goal, colorName(c)) else junctionGoal(l.goal),
      if (l.has(JunctionTwist.flawless)) junctionTwistFlawless,
      if (l.has(JunctionTwist.night)) junctionTwistNight,
      if (l.has(JunctionTwist.expressOnly)) junctionTwistExpress,
      if (l.has(JunctionTwist.threeTunnels)) junctionTwistThree,
      if (l.has(JunctionTwist.dusk)) junctionTwistDusk,
      if (l.has(JunctionTwist.swap)) junctionTwistSwap,
    ].join(' · ');
  }

  String junctionTag(JunctionLevel l) {
    if (l.boss) {
      return junctionBoss;
    }
    if (l.color != null) {
      return junctionTagColor(l.goal, colorName(l.color!));
    }
    if (l.has(JunctionTwist.flawless)) {
      return junctionTagFlawless;
    }
    if (l.has(JunctionTwist.night)) {
      return junctionTagNight;
    }
    if (l.has(JunctionTwist.expressOnly)) {
      return junctionTagExpress;
    }
    if (l.has(JunctionTwist.threeTunnels)) {
      return junctionTagThree;
    }
    if (l.has(JunctionTwist.dusk)) {
      return junctionTagDusk;
    }
    if (l.has(JunctionTwist.swap)) {
      return junctionTagSwap;
    }
    return junctionTagTrains(l.goal);
  }

  String junctionChapter(int tab) => switch (tab) {
    0 => junctionChapter1,
    1 => junctionChapter2,
    2 => junctionChapter3,
    _ => junctionExtra,
  };
}
