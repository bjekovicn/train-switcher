import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/ride/domain/entities/gift_kind.dart';

/// What a finished game did to today's missions: the ones it completed, and the stash item for completing all three
/// (null when not now).
class MissionsResultEntity {
  const MissionsResultEntity({this.done = const [], this.bonus});

  final List<MissionProgressEntity> done;
  final GiftKind? bonus;
}
