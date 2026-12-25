import '/app/junction/domain/entities/junction_record_entity.dart';
import '/app/junction/domain/logic/junction_level.dart';

/// Junction progress on this phone: stars per level, fails in a row, the daily level and its streak.
abstract interface class JunctionRepository {
  /// Stars of every played level by number (0 = skipped with a rewarded ad).
  Map<int, int> get stars;

  /// The first level not played yet (levels unlock one after another).
  int get next;

  /// Fails in a row on level [number] since its last clear (3 offer a skip).
  int fails(int number);

  /// Today on this phone, as `2026-12-10`.
  String get today;

  /// Stars of the daily level of [day], or null when it was not won.
  int? dailyStars(String day);

  /// Days in a row with the daily level won (0 when a day was missed).
  int get dailyStreak;

  /// Chapters (0–3) with every level cleared, for the Junction locomotives.
  int get chaptersCleared;

  /// Levels played on this phone (won or lost), for the full-screen ad rules.
  int get games;

  /// Saves a finished level and puts its gifts into nothing: the caller adds [JunctionRecordEntity.gifts] to the stash.
  Future<JunctionRecordEntity> record(JunctionLevel level, {required bool won, required int stars});

  /// Skips level [number] after a rewarded ad (0 stars, no gift).
  Future<void> skip(int number);
}
