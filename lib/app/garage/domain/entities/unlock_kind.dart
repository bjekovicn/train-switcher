/// What a locomotive needs to unlock. Any one of its ways (`UnlockWayEntity`) is enough.
enum UnlockKind {
  /// Passengers brought home, in all games.
  passengers,

  /// Games played.
  games,

  /// Top speed ever reached (km/h).
  topKmh,

  /// Tunnels ridden through, in all games.
  tunnels,

  /// Stars from daily missions (counted, never spent).
  stars,

  /// Day 7 of the daily reward was taken once (1 = yes).
  week,

  /// Every other locomotive with a milestone is unlocked.
  others,

  /// Junction chapters with every level cleared.
  junction,
}
