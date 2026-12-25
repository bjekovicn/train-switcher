import '/app/leaderboard/data/models/leaderboard_entry_model.dart';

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

  final List<LeaderboardEntryModel> entries;
  final LeaderboardEntryModel? me;

  Map<String, Object?> toJson() => {
    'entries': [for (final LeaderboardEntryModel e in entries) e.toJson()],
    'me': me?.toJson(),
  };
}
