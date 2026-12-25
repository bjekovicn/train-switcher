import 'dart:math' as math;

import '/app/daily/domain/entities/daily_mission.dart';

/// One of today's missions: its kind and difficulty (0 easy, 1 medium, 2 hard).
class MissionPickEntity {
  const MissionPickEntity(this.mission, this.tier);

  final DailyMission mission;
  final int tier;

  int get goal => mission.goals[tier];

  /// Stars it gives: 1, 2 or 3.
  int get stars => tier + 1;

  /// The 3 missions of day [day] (days since the epoch): easy, medium, hard, 3 different kinds.
  static List<MissionPickEntity> ofDay(int day) {
    final math.Random r = math.Random(day * 7919 + 17);
    final List<DailyMission> pool = List.of(DailyMission.values);
    return [for (int tier = 0; tier < 3; tier++) MissionPickEntity(pool.removeAt(r.nextInt(pool.length)), tier)];
  }
}
