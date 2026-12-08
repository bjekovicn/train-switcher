import '/app/achievements/domain/ride_achievement.dart';

/// Achievement IDs from Play Console (Play Games Services → Achievements → Get resources).
/// Empty means "not set up yet": that achievement is not sent.
abstract final class AchievementIds {
  static const Map<RideAchievement, String> android = {
    RideAchievement.firstRide: 'CgkIpP_Bq4MCEAIQEg',
    RideAchievement.switchman: 'CgkIpP_Bq4MCEAIQBw',
    RideAchievement.fullCombo: 'CgkIpP_Bq4MCEAIQCA',
    RideAchievement.flawless: 'CgkIpP_Bq4MCEAIQCg',
    RideAchievement.express: 'CgkIpP_Bq4MCEAIQBg',
    RideAchievement.lightning: 'CgkIpP_Bq4MCEAIQDg',
    RideAchievement.railRocket: 'CgkIpP_Bq4MCEAIQCQ',
    RideAchievement.mole: 'CgkIpP_Bq4MCEAIQEw',
    RideAchievement.giftHunter: 'CgkIpP_Bq4MCEAIQDQ',
    RideAchievement.notFooled: 'CgkIpP_Bq4MCEAIQCw',
    RideAchievement.passengers1000: 'CgkIpP_Bq4MCEAIQBA',
    RideAchievement.nationalLine: 'CgkIpP_Bq4MCEAIQEA',
    RideAchievement.fourDigits: 'CgkIpP_Bq4MCEAIQDw',
    RideAchievement.bigLeague: 'CgkIpP_Bq4MCEAIQAw',
    RideAchievement.fourTracks: 'CgkIpP_Bq4MCEAIQBQ',
    RideAchievement.luckyOne: 'CgkIpP_Bq4MCEAIQEQ',
    RideAchievement.packedPlatform: 'CgkIpP_Bq4MCEAIQDA',
  };
}
