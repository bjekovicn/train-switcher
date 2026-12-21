import '/app/garage/domain/entities/locomotive.dart';

/// One row of the leaderboard: a player's best points and the top speed of that game.
class LeaderboardEntryEntity {
  const LeaderboardEntryEntity({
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

  // equal rows mean nothing changed, so a fresh list that is the same as the cached one is not shown again
  @override
  bool operator ==(Object other) =>
      other is LeaderboardEntryEntity &&
      other.rank == rank &&
      other.name == name &&
      other.score == score &&
      other.topKmh == topKmh &&
      other.isMe == isMe &&
      other.loco == loco;

  @override
  int get hashCode => Object.hash(rank, name, score, topKmh, isMe, loco);
}
