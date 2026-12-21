import 'package:fpdart/fpdart.dart';

import '/app/achievements/domain/entities/ride_achievement.dart';
import '/app/ride/domain/entities/ride_summary.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';
import '/core/error_handling/failure.dart';

/// Play Games achievements. Progress is kept on the phone; Play Games keeps what it could not send yet.
abstract interface class AchievementsRepository {
  /// The achievement IDs from Play Console are in the game.
  bool get isConfigured;

  /// Sends the progress after a game (at the end, never during a ride) and returns the achievements
  /// this game unlocked.
  Future<List<RideAchievement>> report(RideSummary game, PlayerStatsEntity totals);

  /// Google's own achievements screen.
  Future<Either<Failure, Unit>> show();
}
