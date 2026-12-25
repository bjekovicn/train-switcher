import 'package:fpdart/fpdart.dart';

import '/app/scores/domain/entities/game_mode.dart';
import '/core/error_handling/failure.dart';

/// Best scores, one per game mode, kept on this device only (the game is offline).
abstract interface class ScoresRepository {
  int best(GameMode mode);

  /// Saves [score] if it beats the best one. Right side: true when it is a new best.
  Future<Either<Failure, bool>> submit(GameMode mode, int score);
}
