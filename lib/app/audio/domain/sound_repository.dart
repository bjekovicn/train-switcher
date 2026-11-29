import '/app/audio/domain/game_sound.dart';

abstract interface class SoundRepository {
  /// Prepares every sound. Safe to call more than once.
  Future<void> init();

  /// Plays a sound effect; does nothing while effects are off or when the sound cannot be played.
  void play(GameSound sound);

  /// The game asks for background music (one synthesized loop) or stops it. It plays only while
  /// music is on in the settings.
  void music({required bool on});

  /// Settings: music and sound effects, each on or off.
  set musicOn(bool value);

  set effectsOn(bool value);
}
