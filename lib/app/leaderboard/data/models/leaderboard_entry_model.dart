import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';

/// One row of the leaderboard as it is kept on the phone (JSON in shared_preferences).
class LeaderboardEntryModel {
  const LeaderboardEntryModel({
    required this.rank,
    required this.name,
    required this.score,
    required this.topKmh,
    required this.isMe,
    required this.loco,
  });

  factory LeaderboardEntryModel.fromJson(Map<String, Object?> m) => LeaderboardEntryModel(
    rank: m['rank']! as int,
    name: m['name']! as String,
    score: m['score']! as int,
    topKmh: m['kmh'] as int?,
    isMe: m['me']! as bool,
    loco: m['loco'] as String?,
  );

  factory LeaderboardEntryModel.fromEntity(LeaderboardEntryEntity entity) => LeaderboardEntryModel(
    rank: entity.rank,
    name: entity.name,
    score: entity.score,
    topKmh: entity.topKmh,
    isMe: entity.isMe,
    loco: entity.loco?.name,
  );

  final int rank;
  final String name;
  final int score;
  final int? topKmh;
  final bool isMe;

  /// The name of the garage locomotive.
  final String? loco;

  Map<String, Object?> toJson() => {
    'rank': rank,
    'name': name,
    'score': score,
    'kmh': topKmh,
    'me': isMe,
    'loco': loco,
  };

  LeaderboardEntryEntity toEntity() => LeaderboardEntryEntity(
    rank: rank,
    name: name,
    score: score,
    topKmh: topKmh,
    isMe: isMe,
    loco: Locomotive.values.where((l) => l.name == loco).firstOrNull,
  );
}
