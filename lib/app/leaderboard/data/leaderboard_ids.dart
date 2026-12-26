/// Leaderboard IDs from App Store Connect and Play Console. Empty means "not set up yet": the home
/// screen then says the leaderboard is coming soon and nothing is sent.
///
/// Android also needs the Play Games project ID in `android/app/src/main/res/values/games_ids.xml`.
abstract final class LeaderboardIds {
  /// Game Center, Classic leaderboard (all time).
  static const String iosAllTime = '';

  /// Play Games: one leaderboard; the game shows only its all-time view.
  static const String android = 'CgkIpP_Bq4MCEAIQAQ';
}
