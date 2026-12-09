/// Every sound in the game. All are synthesized (same synth as the prototype), no sound files.
enum GameSound {
  /// Switch lever: metal "ka-chunk" (short scrape, then a heavy latch).
  lever,
  ding1,
  ding2,
  ding3,
  ding4,
  ding5,
  wrong,
  crash,

  /// Express: warning beeps, then the horn.
  express,
  whistle,
  banner,

  /// Roadworks appear.
  warn,

  /// Ride gifts: a life, a rocket, a bait gift, a shield, slow motion, a magnet.
  gift,
  rocket,
  trap,
  shield,
  slow,
  magnet,

  /// The shield took a mistake.
  shieldPop,

  /// Extra car joins, and uncouples.
  carJoin,
  carLeft,

  /// A tap on the speedometer.
  boost,

  /// A timed gift's last two seconds: one soft tick per second.
  tick,

  /// The ride train's own horn, now and then: a short and a long two-note blast.
  horn,

  /// Combo up to x2..x5: a short rising chord, one step higher per level.
  combo2,
  combo3,
  combo4,
  combo5,

  /// A mistake ended a combo: a falling slide.
  comboLost,

  /// New record on the game over screen.
  fanfare,

  /// Horns of the garage locomotives (the classic one is [horn]).
  hornSteam,
  hornDiesel,
  hornElectric,
  hornSoko,
  hornNight,
  hornStreamliner,
  hornUsa,
  hornSwiss,
  hornAustrian,
  hornGerman,
  hornItalian,
  hornTurkey,
  hornKorea,
  hornSpain,
  hornFrench,
  hornBullet,
  hornChina,
  hornMaglev,
  hornGold,

  /// Our own three-note station chime before an announcement.
  stationChime,

  /// The electric locomotive's overhead line now and then: a crackling "bzzz bzz".
  zap,
}
