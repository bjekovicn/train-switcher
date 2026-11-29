import 'package:fpdart/fpdart.dart';

import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_period.dart';
import '/core/error_handling/failure.dart';

/// The ride leaderboard on Game Center (iOS) and Google Play Games (Android). This is the one online
/// part of the game; everything else works offline.
abstract interface class LeaderboardRepository {
  /// False until the leaderboard IDs are filled in (see `leaderboard_ids.dart`).
  bool get isConfigured;

  /// Signs in with the platform account (automatic; the nickname comes from that account) and sends a
  /// score that is still waiting for the internet.
  Future<Either<Failure, Unit>> signIn();

  Future<Either<Failure, List<LeaderboardEntry>>> top(LeaderboardPeriod period, {int count = 25});

  /// Sends a finished game. When it cannot be sent now (offline, not signed in), the best unsent score is
  /// kept and sent on the next [signIn].
  Future<Either<Failure, Unit>> submit({required int score, required int topKmh});
}
