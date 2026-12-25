import '/app/haptics/domain/entities/haptic.dart';

abstract interface class HapticsRepository {
  /// Off in the settings: nothing vibrates.
  abstract bool on;

  /// Phones without a vibrator are skipped quietly.
  void play(Haptic h);
}
