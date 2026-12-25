import '/app/leaderboard/data/mappers/leaderboard_entry_mapper.dart';
import '/app/leaderboard/data/models/leaderboard_entry_model.dart';
import '/app/leaderboard/data/models/leaderboard_top_model.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';

extension LeaderboardTopModelMapper on LeaderboardTopModel {
  LeaderboardTopEntity toEntity() =>
      LeaderboardTopEntity(entries: [for (final LeaderboardEntryModel e in entries) e.toEntity()], me: me?.toEntity());
}

extension LeaderboardTopEntityMapper on LeaderboardTopEntity {
  LeaderboardTopModel toModel() =>
      LeaderboardTopModel(entries: [for (final LeaderboardEntryEntity e in entries) e.toModel()], me: me?.toModel());
}
