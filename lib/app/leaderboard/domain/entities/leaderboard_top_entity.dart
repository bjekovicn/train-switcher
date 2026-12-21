import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';

/// The all-time leaderboard as the home screen shows it: the best players and the signed-in player.
class LeaderboardTopEntity {
  const LeaderboardTopEntity({required this.entries, required this.me});

  /// The best players, best first (at most 20).
  final List<LeaderboardEntryEntity> entries;

  /// The signed-in player's own best, wherever it ranks; null when they have no score yet.
  final LeaderboardEntryEntity? me;

  /// True when [me] is not among [entries], so it is shown under the list.
  bool get meBelow => me != null && !entries.any((e) => e.isMe);

  @override
  bool operator ==(Object other) =>
      other is LeaderboardTopEntity &&
      other.me == me &&
      other.entries.length == entries.length &&
      [for (int i = 0; i < entries.length; i++) other.entries[i] == entries[i]].every((same) => same);

  @override
  int get hashCode => Object.hash(me, Object.hashAll(entries));
}
