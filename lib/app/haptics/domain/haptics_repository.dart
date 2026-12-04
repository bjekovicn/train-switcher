/// Vibration at the moments that matter; never on a lever or speedometer tap.
enum Haptic {
  /// A life lost: strong, two short pulses.
  lifeLost,

  /// Game over.
  gameOver,

  /// New record: three pulses.
  record,

  /// A gift taken: light.
  gift,

  /// The shield took a mistake: light, double.
  shieldSaved,

  /// Combo up: a very light tick.
  combo,
}

abstract interface class HapticsRepository {
  /// Off in the settings: nothing vibrates.
  abstract bool on;

  /// Phones without a vibrator are skipped quietly.
  void play(Haptic h);
}
