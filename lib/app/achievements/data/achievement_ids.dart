import '/app/achievements/domain/entities/ride_achievement.dart';

/// Achievement IDs from Play Console (Play Games Services → Achievements → Get resources).
/// Empty means "not set up yet": that achievement is not sent.
abstract final class AchievementIds {
  static const Map<RideAchievement, String> android = {
    RideAchievement.firstRide: 'CgkIpP_Bq4MCEAIQGQ',
    RideAchievement.switchman: 'CgkIpP_Bq4MCEAIQIQ',
    RideAchievement.fullCombo: 'CgkIpP_Bq4MCEAIQHA',
    RideAchievement.flawless: 'CgkIpP_Bq4MCEAIQGA',
    RideAchievement.express: 'CgkIpP_Bq4MCEAIQGg',
    RideAchievement.lightning: 'CgkIpP_Bq4MCEAIQIw',
    RideAchievement.railRocket: 'CgkIpP_Bq4MCEAIQHQ',
    RideAchievement.mole: 'CgkIpP_Bq4MCEAIQFg',
    RideAchievement.giftHunter: 'CgkIpP_Bq4MCEAIQHw',
    RideAchievement.notFooled: 'CgkIpP_Bq4MCEAIQIA',
    RideAchievement.passengers5000: 'CgkIpP_Bq4MCEAIQFw',
    RideAchievement.nationalLine: 'CgkIpP_Bq4MCEAIQGw',
    RideAchievement.fourDigits: 'CgkIpP_Bq4MCEAIQFA',
    RideAchievement.bigLeague: 'CgkIpP_Bq4MCEAIQIg',
    RideAchievement.fourTracks: 'CgkIpP_Bq4MCEAIQJA',
    RideAchievement.luckyOne: 'CgkIpP_Bq4MCEAIQFQ',
    RideAchievement.packedPlatform: 'CgkIpP_Bq4MCEAIQHg',
  };
}
