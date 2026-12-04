import '/app/achievements/domain/ride_achievement.dart';

/// Achievement IDs from Play Console (Play Games Services → Achievements → Get resources).
/// Empty means "not set up yet": that achievement is not sent.
abstract final class AchievementIds {
  static const Map<RideAchievement, String> android = {
    RideAchievement.firstRide: '',
    RideAchievement.switchman: '',
    RideAchievement.fullCombo: '',
    RideAchievement.flawless: '',
    RideAchievement.express: '',
    RideAchievement.lightning: '',
    RideAchievement.railRocket: '',
    RideAchievement.mole: '',
    RideAchievement.giftHunter: '',
    RideAchievement.notFooled: '',
    RideAchievement.passengers1000: '',
    RideAchievement.nationalLine: '',
    RideAchievement.fourDigits: '',
    RideAchievement.bigLeague: '',
    RideAchievement.fourTracks: '',
    RideAchievement.luckyOne: '',
    RideAchievement.packedPlatform: '',
  };
}
