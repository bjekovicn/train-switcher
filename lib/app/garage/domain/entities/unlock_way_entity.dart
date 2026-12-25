import '/app/garage/domain/entities/unlock_kind.dart';

/// One way to unlock a locomotive: reach [goal] of [kind].
class UnlockWayEntity {
  const UnlockWayEntity(this.kind, this.goal);

  final UnlockKind kind;
  final int goal;
}
