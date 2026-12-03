/// Leaderboard IDs from App Store Connect and Play Console. Empty means "not set up yet": the home
/// screen then says the leaderboard is coming soon and nothing is sent.
///
/// Android also needs the Play Games project ID in `android/app/src/main/res/values/games_ids.xml`.
abstract final class LeaderboardIds {
  /// Game Center, Classic leaderboard (all time).
  static const String iosAllTime = '';

  /// Game Center, Recurring leaderboard (1 week).
  static const String iosWeekly = '';

  /// Play Games: one leaderboard; Google keeps the weekly and the all-time view itself.
  static const String android = 'CgkIpP_Bq4MCEAIQAQ';
}
