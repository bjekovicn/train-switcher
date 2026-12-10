import '/app/junction/domain/junction_level.dart';
import '/app/ride/domain/ride_event.dart';

/// What a finished Junction level gave.
class JunctionRecord {
  const JunctionRecord({this.gifts = const [], this.chapterDone, this.bonus = const [], this.extraOpened = false});

  /// Stash items for the first clear of the level (or of today's daily level); empty on a replay.
  final List<GiftKind> gifts;

  /// The chapter (0–2) whose last level this clear finished, for its locomotive.
  final int? chapterDone;

  /// Three bonus stash items when a chapter got all 30 stars for the first time.
  final List<GiftKind> bonus;

  /// Level 30 was cleared for the first time: the extra lines are open.
  final bool extraOpened;
}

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

  /// Saves a finished level and puts its gifts into nothing: the caller adds [JunctionRecord.gifts] to the stash.
  Future<JunctionRecord> record(JunctionLevel level, {required bool won, required int stars});

  /// Skips level [number] after a rewarded ad (0 stars, no gift).
  Future<void> skip(int number);
}
