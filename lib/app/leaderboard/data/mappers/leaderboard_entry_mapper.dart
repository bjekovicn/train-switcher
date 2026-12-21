import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/data/models/leaderboard_entry_model.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';

extension LeaderboardEntryModelMapper on LeaderboardEntryModel {
  LeaderboardEntryEntity toEntity() => LeaderboardEntryEntity(
    rank: rank,
    name: name,
    score: score,
    topKmh: topKmh,
    isMe: isMe,
    loco: Locomotive.values.where((l) => l.name == loco).firstOrNull,
  );
}

extension LeaderboardEntryEntityMapper on LeaderboardEntryEntity {
  LeaderboardEntryModel toModel() =>
      LeaderboardEntryModel(rank: rank, name: name, score: score, topKmh: topKmh, isMe: isMe, loco: loco?.name);
}
