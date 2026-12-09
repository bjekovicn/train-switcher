import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '/app/audio/data/sources/sound_synth.dart';
import '/app/audio/domain/game_sound.dart';
import '/app/audio/domain/sound_repository.dart';

/// Every sound is synthesized once at start and kept in two players, so the same sound can
/// overlap itself (two quick lever taps).
///
/// Sound effects play in `PlayerMode.lowLatency` (Android SoundPool), not through MediaPlayer. MediaPlayer crashed
/// the app on some phones when an effect ended (`IllegalStateException` in `prepareAsync` called from
/// `onCompletion`, native and not catchable from Dart). SoundPool cannot play bytes, so every synthesized sound is
/// written once to a WAV file in the temporary folder. Music and the hum loop, so they never complete; they stay
/// on MediaPlayer, but also from a file (a file has a known length, bytes looked like a live stream).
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
  set effectsOn(bool value) {
    _effectsOn = value;
    _applyHum();
  }

  AudioPlayer? _hum;
  bool _humWanted = false;
  bool _humPlaying = false;

  @override
  void hum({required bool on}) {
    if (_humWanted == on) {
      return;
    }
    _humWanted = on;
    _applyHum();
  }

  void _applyHum() {
    final AudioPlayer? h = _hum;
    final bool play = _humWanted && _effectsOn;
    if (h == null || play == _humPlaying) {
      return;
    }
    _humPlaying = play;
    (play ? h.resume() : h.pause()).catchError((Object _) {});
  }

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
    final Directory dir;
    try {
      dir = await getTemporaryDirectory();
    } catch (_) {
      // No folder for the sounds: the game runs silent.
      return;
    }
    final SoundSynth synth = SoundSynth();
    for (final GameSound s in GameSound.values) {
      try {
        final String path = await _write(dir, 'sfx_${s.name}', synth.build(s));
        final List<AudioPlayer> list = [];
        // a locomotive's horn and the chime never overlap themselves: one player is enough
        final int players = s.index >= GameSound.hornSteam.index ? 1 : 2;
        for (int i = 0; i < players; i++) {
          final AudioPlayer p = AudioPlayer();
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(DeviceFileSource(path, mimeType: 'audio/wav'));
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
      await m.setSource(DeviceFileSource(await _write(dir, 'music', synth.buildMusic()), mimeType: 'audio/wav'));
      _music = m;
      _applyMusic();
    } catch (_) {
      // No music is fine.
    }
    try {
      final AudioPlayer h = AudioPlayer();
      await h.setReleaseMode(ReleaseMode.loop);
      await h.setVolume(0.3);
      await h.setSource(DeviceFileSource(await _write(dir, 'hum', synth.buildHum()), mimeType: 'audio/wav'));
      _hum = h;
      _applyHum();
    } catch (_) {
      // No hum is fine.
    }
  }

  Future<String> _write(Directory dir, String name, Uint8List wav) async {
    final File f = File('${dir.path}/ts_$name.wav');
    await f.writeAsBytes(wav, flush: true);
    return f.path;
  }

  FlutterTts? _tts;

  /// Languages asked before: the voice to use for each (or null when the phone has none close enough).
  final Map<String, String?> _voiceLang = {};

  @override
  Future<void> announce(String language, String text) async {
    if (!_effectsOn) {
      return;
    }
    try {
      final FlutterTts tts = _tts ??= FlutterTts();
      final String? lang = _voiceLang.containsKey(language)
          ? _voiceLang[language]
          : _voiceLang[language] = await _pickLanguage(tts, language);
      if (lang == null) {
        return;
      }
      await tts.setLanguage(lang);
      await tts.setSpeechRate(0.45);
      await tts.setVolume(0.85);
      await tts.stop();
      await tts.speak(text);
    } catch (_) {
      // No voice: the chime alone is fine.
    }
  }

  // The exact language when the phone has it, else the same language of another country (de-CH -> de-DE).
  Future<String?> _pickLanguage(FlutterTts tts, String language) async {
    if (await tts.isLanguageAvailable(language) == true) {
      return language;
    }
    final String base = language.split('-').first;
    final Object? all = await tts.getLanguages;
    if (all is List) {
      for (final Object? l in all) {
        final String tag = '$l'.replaceAll('_', '-');
        if (tag.toLowerCase().startsWith('$base-') || tag.toLowerCase() == base) {
          return tag;
        }
      }
    }
    return null;
  }

  @override
  void stopAnnouncement() {
    _tts?.stop().catchError((Object _) => 0);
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
    // SoundPool never reports the end of a sound, so the player still counts as playing: stop first (back to the
    // start), then resume starts a new stream.
    p.stop().then((_) => p.resume()).catchError((Object _) {});
  }
}
