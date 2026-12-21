import 'package:fpdart/fpdart.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/core/error_handling/failure.dart';

/// The garage on this phone: which locomotives are unlocked and which one drives. An unlocked locomotive
/// stays unlocked, even if a milestone changes later.
abstract interface class GarageRepository {
  Locomotive get selected;
  Set<Locomotive> get owned;

  /// Unlocked but not looked at in the garage yet (a dot on the Garage button).
  Set<Locomotive> get unseen;

  Future<Either<Failure, Unit>> select(Locomotive loco);

  /// Unlocks every locomotive whose milestone [progress] reaches and returns the new ones.
  Future<List<Locomotive>> unlock(GarageProgress progress);

  Future<void> markSeen(Locomotive loco);
}
