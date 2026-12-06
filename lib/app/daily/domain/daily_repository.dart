import 'package:fpdart/fpdart.dart';

import '/app/daily/domain/daily_mission.dart';
import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_summary.dart';
import '/core/error_handling/failure.dart';

/// Daily reward and daily missions, on the phone only. A day is the phone's local date.
abstract interface class DailyRepository {
  /// The reward day (1–7) waiting to be taken today, or null when it was taken.
  int? get rewardDue;

  /// The reward day taken today, or 0.
  int get rewardDay;

  /// Takes today's reward; it goes into the next game ([times] 2 when doubled with a rewarded ad).
  Future<Either<Failure, Unit>> claimReward({int times = 1});

  /// Bonus effects waiting for the next game.
  List<RideBonus> get pendingBonus;

  /// Hands the waiting bonus to a game that starts now.
  Future<List<RideBonus>> takeBonus();

  List<MissionProgress> get missions;

  /// Adds a finished game to today's missions and returns the missions it completed.
  Future<List<DailyMission>> recordGame(RideSummary game);

  /// Day 7 of the daily reward was taken at least once (it unlocks the gold locomotive).
  bool get weekDone;

  /// Stars from every mission ever done.
  int get stars;

  /// A game was finished today (the reminder is not needed today).
  bool get playedToday;
}
