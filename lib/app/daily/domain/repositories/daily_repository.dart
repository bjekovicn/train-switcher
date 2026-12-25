import 'package:fpdart/fpdart.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/daily/domain/entities/missions_result_entity.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_summary.dart';
import '/core/error_handling/failure.dart';

/// Daily reward, the stash, the streak of days and the daily missions, on the phone only. A day is the phone's
/// local date.
abstract interface class DailyRepository {
  /// The reward day (1–7) waiting to be taken today, or null when it was taken.
  int? get rewardDue;

  /// The reward day taken today, or 0.
  int get rewardDay;

  /// The streak shown on home: today's day once claimed, yesterday's until then, 0 when broken.
  int get streak;

  /// The day a rewarded ad would keep after one missed day (at most once a week), or null.
  int? get streakSaveDay;

  /// Keeps the streak after one missed day (call after the rewarded ad); today's reward is then the next day.
  Future<Either<Failure, Unit>> saveStreak();

  /// Takes today's reward into the stash ([times] 2 when doubled with a rewarded ad). Day 7 also gives stars.
  Future<Either<Failure, Unit>> claimReward({int times = 1});

  /// Items in the stash (shield, magnet, extra car, life), turned on by the player during a ride.
  Map<GiftKind, int> get stash;

  /// Puts one random stash item (shield, magnet or extra car) into the stash and returns it (a rewarded ad on the end
  /// screen).
  Future<GiftKind> giftToStash();

  /// Puts [kinds] into the stash (gifts from a Junction level).
  Future<void> addToStash(List<GiftKind> kinds);

  /// Takes one [kind] out of the stash; false when there is none.
  Future<bool> useStash(GiftKind kind);

  List<MissionProgressEntity> get missions;

  /// Today's missions as they would be if [game] ended now (nothing is saved); for the ride's HUD and pause.
  List<MissionProgressEntity> preview(RideSummary game);

  /// Adds a finished game to today's missions: the missions it completed and the stash item for all three.
  Future<MissionsResultEntity> recordGame(RideSummary game);

  /// One mission a day that is not done can be swapped for another of the same difficulty (after a rewarded ad).
  bool get canSwap;
  Future<Either<Failure, Unit>> swapMission(int index);

  /// All three of today's missions are done.
  bool get allDone;

  /// Day 7 of the daily reward was taken at least once (it unlocks the gold locomotive).
  bool get weekDone;

  /// Stars from every mission ever done and every chest.
  int get stars;

  /// A game was finished today (the reminder is not needed today).
  bool get playedToday;
}
