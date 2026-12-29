import '/app/audio/domain/entities/audio_sound.dart';

abstract interface class AudioRepository {
  /// Prepares every sound. Safe to call more than once.
  Future<void> init();

  /// An announcement comes soon: starts the phone's voice in the background, so it is ready in time. The voice is never
  /// started before a ride needs it.
  void prepareAnnouncement();

  /// Speaks [text] in [language] (BCP 47) with the phone's own voice, when sound effects are on and the phone has a
  /// voice for that language (or the same language of another country). Never waits for the speech to end.
  Future<void> announce(String language, String text);

  void stopAnnouncement();

  /// Plays a sound effect; does nothing while effects are off or when the sound cannot be played.
  void play(AudioSound sound);

  /// The game asks for background music (a synthesized loop) or stops it. It plays only while
  /// music is on in the settings.
  void music({required bool on});

  /// A new game: switches to the other background music (the first, classic one and the playful one take turns;
  /// each goes on where it stopped).
  void nextMusic();

  /// The maglev's electric hum while it rides (a loop). Plays only while sound effects are on.
  void hum({required bool on});

  /// Settings: music and sound effects, each on or off.
  set musicOn(bool value);

  set effectsOn(bool value);
}
