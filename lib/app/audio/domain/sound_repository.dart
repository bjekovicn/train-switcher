import '/app/audio/domain/game_sound.dart';

abstract interface class SoundRepository {
  /// Prepares every sound. Safe to call more than once.
  Future<void> init();

  /// Plays a sound; does nothing while muted or when the sound cannot be played.
  void play(GameSound sound);

  /// Background music (one synthesized loop) on or off. Stays off while muted.
  void music({required bool on});

  set muted(bool value);
}
