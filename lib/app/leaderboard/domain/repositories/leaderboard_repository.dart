import 'package:fpdart/fpdart.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/core/error_handling/failure.dart';

/// The ride leaderboard on Game Center (iOS) and Google Play Games (Android). This is the one online
/// part of the game; everything else works offline.
abstract interface class LeaderboardRepository {
  /// False until the leaderboard IDs are filled in (see `leaderboard_ids.dart`).
  bool get isConfigured;

  /// Signs in with the platform account (the nickname comes from that account) and sends a score that is
  /// still waiting for the internet. With [prompt] false nothing is shown to the player: it only goes on
  /// when the platform has already signed them in.
  Future<Either<Failure, Unit>> signIn({bool prompt = true});

  /// The all-time top [count] and the signed-in player's own rank and best, also when outside the top. A loaded
  /// list is kept on the phone as [cached].
  Future<Either<Failure, LeaderboardTopEntity>> top({int count = 20});

  /// The list as it was last loaded (kept on the phone), so home shows it at once; null before the first load.
  LeaderboardTopEntity? get cached;

  /// Sends a finished game. When it cannot be sent now (offline, not signed in), the best unsent score is
  /// kept and sent on the next [signIn].
  /// [loco] goes with it, so the list can show the locomotive of each record.
  Future<Either<Failure, Unit>> submit({required int score, required int topKmh, required Locomotive loco});
}
