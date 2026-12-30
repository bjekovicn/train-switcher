/// What the guided first ride says now, in the order it comes.
enum TutorialStep {
  none,

  /// The train rolls towards the first junction: what the game is about.
  start,

  /// Everything waits: a car and the station of its colour.
  match,

  /// Everything waits: a tap anywhere moves the lever too.
  anywhere,

  /// The player's own junction.
  yourTurn,

  /// The right track was picked.
  praise,

  /// Everything waits: a rocket on the right track.
  gift,

  /// The rocket runs.
  rocket,

  /// From now on a mistake costs a life.
  lives,

  /// The speedometer.
  speed;

  /// The train waits for the right tap.
  bool get holds => this == match || this == anywhere || this == gift;
}
