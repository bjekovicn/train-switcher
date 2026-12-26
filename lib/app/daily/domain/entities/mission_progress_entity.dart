import '/app/daily/domain/entities/daily_mission.dart';
import '/app/daily/domain/entities/mission_pick_entity.dart';

/// One of today's missions and how far the player is.
class MissionProgressEntity {
  const MissionProgressEntity(this.pick, this.value);

  final MissionPickEntity pick;
  final double value;

  DailyMission get mission => pick.mission;
  int get goal => pick.goal;
  int get stars => pick.stars;
  bool get done => value >= goal;

  @override
  bool operator ==(Object other) =>
      other is MissionProgressEntity &&
      other.mission == mission &&
      other.pick.tier == pick.tier &&
      other.value == value;

  @override
  int get hashCode => Object.hash(mission, pick.tier, value);
}
