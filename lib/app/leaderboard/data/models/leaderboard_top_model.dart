import '/app/leaderboard/data/models/leaderboard_entry_model.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';

/// The leaderboard as it is kept on the phone (JSON in shared_preferences).
class LeaderboardTopModel {
  const LeaderboardTopModel({required this.entries, required this.me});

  factory LeaderboardTopModel.fromJson(Map<String, Object?> m) => LeaderboardTopModel(
    entries: [
      for (final Object? e in m['entries']! as List<Object?>)
        LeaderboardEntryModel.fromJson(e! as Map<String, Object?>),
    ],
    me: m['me'] == null ? null : LeaderboardEntryModel.fromJson(m['me']! as Map<String, Object?>),
  );

  factory LeaderboardTopModel.fromEntity(LeaderboardTopEntity entity) {
    final LeaderboardEntryEntity? me = entity.me;
    return LeaderboardTopModel(
      entries: [for (final LeaderboardEntryEntity e in entity.entries) LeaderboardEntryModel.fromEntity(e)],
      me: me == null ? null : LeaderboardEntryModel.fromEntity(me),
    );
  }

  final List<LeaderboardEntryModel> entries;
  final LeaderboardEntryModel? me;

  Map<String, Object?> toJson() => {
    'entries': [for (final LeaderboardEntryModel e in entries) e.toJson()],
    'me': me?.toJson(),
  };

  LeaderboardTopEntity toEntity() =>
      LeaderboardTopEntity(entries: [for (final LeaderboardEntryModel e in entries) e.toEntity()], me: me?.toEntity());
}
