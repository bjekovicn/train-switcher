import '/app/garage/domain/locomotive.dart';

/// One row of the leaderboard: a player's best points and the top speed of that game.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.score,
    required this.topKmh,
    required this.isMe,
    this.loco,
  });

  final int rank;
  final String name;
  final int score;

  /// Top speed of the game that set the score (Game Center context / Play Games score tag); null if unknown.
  final int? topKmh;
  final bool isMe;

  /// The garage locomotive of that game; null for scores sent before the garage (shown as the classic one).
  final Locomotive? loco;
}
