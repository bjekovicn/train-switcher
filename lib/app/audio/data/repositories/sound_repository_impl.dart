import 'package:audioplayers/audioplayers.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/data/sources/sound_synth.dart';
import '/app/audio/domain/game_sound.dart';
import '/app/audio/domain/sound_repository.dart';

/// Every sound is synthesized once at start and kept in two players, so the same sound can
/// overlap itself (two quick lever taps).
@LazySingleton(as: SoundRepository)
class SoundRepositoryImpl implements SoundRepository {
  final Map<GameSound, List<AudioPlayer>> _players = {};
  final Map<GameSound, int> _turn = {};
  Future<void>? _ready;
  bool _effectsOn = true;
  bool _musicOn = true;
  AudioPlayer? _music;
  bool _musicWanted = false;
  bool _musicPlaying = false;

  @override
  set musicOn(bool value) {
    _musicOn = value;
    _applyMusic();
  }

  @override
  set effectsOn(bool value) => _effectsOn = value;

  @override
  void music({required bool on}) {
    if (_musicWanted == on) {
      return;
    }
    _musicWanted = on;
    _applyMusic();
  }

  void _applyMusic() {
    final AudioPlayer? m = _music;
    final bool play = _musicWanted && _musicOn;
    if (m == null || play == _musicPlaying) {
      return;
    }
    _musicPlaying = play;
    (play ? m.resume() : m.pause()).catchError((Object _) {});
  }

  @override
  Future<void> init() => _ready ??= _load();

  Future<void> _load() async {
    // Sounds mix with each other and never ask Android for audio focus. With the default focus every effect takes
    // it, and the system then stops the music after the first sound effect.
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (_) {
      // The default context only means the old behaviour.
    }
    final SoundSynth synth = SoundSynth();
    for (final GameSound s in GameSound.values) {
      try {
        final List<AudioPlayer> list = [];
        for (int i = 0; i < 2; i++) {
          final AudioPlayer p = AudioPlayer();
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(BytesSource(synth.build(s), mimeType: 'audio/wav'));
          list.add(p);
        }
        _players[s] = list;
      } catch (_) {
        // A missing sound never stops the game.
      }
    }
    try {
      final AudioPlayer m = AudioPlayer();
      await m.setReleaseMode(ReleaseMode.loop);
      await m.setVolume(0.35);
      await m.setSource(BytesSource(synth.buildMusic(), mimeType: 'audio/wav'));
      _music = m;
      _applyMusic();
    } catch (_) {
      // No music is fine.
    }
  }

  @override
  void play(GameSound sound) {
    if (!_effectsOn) {
      return;
    }
    final List<AudioPlayer>? list = _players[sound];
    if (list == null) {
      return;
    }
    final int k = (_turn[sound] ?? 0) % list.length;
    _turn[sound] = k + 1;
    final AudioPlayer p = list[k];
    p.seek(Duration.zero).then((_) => p.resume()).catchError((Object _) {});
  }
}
