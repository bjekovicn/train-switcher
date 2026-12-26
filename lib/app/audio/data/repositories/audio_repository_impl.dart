import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '/app/audio/data/services/audio_synth_service.dart';
import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/core/diagnostics/diagnostics.dart';

/// Every sound is synthesized once at start and kept in two players, so the same sound can
/// overlap itself (two quick lever taps).
///
/// Sound effects play in `PlayerMode.lowLatency` (Android SoundPool), not through MediaPlayer. MediaPlayer crashed
/// the app on some phones when an effect ended (`IllegalStateException` in `prepareAsync` called from
/// `onCompletion`, native and not catchable from Dart). SoundPool cannot play bytes, so every synthesized sound is
/// written once to a WAV file in the temporary folder. Music and the hum loop, so they never complete; they stay
/// on MediaPlayer, but also from a file (a file has a known length, bytes looked like a live stream).
///
/// Logging: every audio error (Dart or reported by the native player) goes to Crashlytics as a non-fatal with
/// reason `audio`, and loading, music, hum and every played effect leave a Crashlytics log line, so a crash
/// report shows the last sounds before it.
@LazySingleton(as: AudioRepository)
class AudioRepositoryImpl implements AudioRepository {
  final Map<AudioSound, List<AudioPlayer>> _players = {};
  final Map<AudioSound, int> _turn = {};
  Future<void>? _ready;
  bool _effectsOn = true;
  bool _musicOn = true;
  AudioPlayer? _music;

  /// Both music loops, loaded; [_music] is the one this game plays.
  final List<AudioPlayer> _tracks = [];
  int _track = math.Random().nextInt(2);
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
    _applyRoar();
  }

  AudioPlayer? _roar;
  bool _roarWanted = false;
  bool _roarPlaying = false;

  @override
  void roar({required bool on}) {
    if (_roarWanted == on) {
      return;
    }
    _roarWanted = on;
    _applyRoar();
  }

  void _applyRoar() {
    final AudioPlayer? r = _roar;
    final bool play = _roarWanted && _effectsOn;
    if (r == null || play == _roarPlaying) {
      return;
    }
    _roarPlaying = play;
    _log('roar ${play ? 'on' : 'off'}');
    // every rocket starts at the start of the loop
    (play ? r.seek(Duration.zero).then((_) => r.resume()) : r.pause()).catchError(
      (Object e, StackTrace st) => _report(e, st, 'roar'),
    );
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
    _log('hum ${play ? 'on' : 'off'}');
    (play ? h.resume() : h.pause()).catchError((Object e, StackTrace st) => _report(e, st, 'hum'));
  }

  @override
  void music({required bool on}) {
    if (_musicWanted == on) {
      return;
    }
    _musicWanted = on;
    _applyMusic();
  }

  @override
  void nextMusic() {
    if (_tracks.length < 2) {
      return;
    }
    final AudioPlayer? was = _music;
    if (was != null && _musicPlaying) {
      was.pause().catchError((Object e, StackTrace st) => _report(e, st, 'music'));
    }
    _track = (_track + 1) % _tracks.length;
    _music = _tracks[_track];
    _musicPlaying = false;
    _log('music track $_track');
    _applyMusic();
  }

  void _applyMusic() {
    final AudioPlayer? m = _music;
    final bool play = _musicWanted && _musicOn;
    if (m == null || play == _musicPlaying) {
      return;
    }
    _musicPlaying = play;
    _log('music ${play ? 'on' : 'off'}');
    (play ? m.resume() : m.pause()).catchError((Object e, StackTrace st) => _report(e, st, 'music'));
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
    } catch (e, st) {
      // The default context only means the old behaviour.
      _report(e, st, 'audio context');
    }
    final Directory dir;
    try {
      dir = await getTemporaryDirectory();
    } catch (e, st) {
      // No folder for the sounds: the game runs silent.
      _report(e, st, 'temporary folder');
      return;
    }
    final AudioSynthService synth = AudioSynthService();
    for (final AudioSound s in AudioSound.values) {
      try {
        final String path = await _write(dir, 'sfx_${s.name}', synth.build(s));
        final List<AudioPlayer> list = [];
        // a locomotive's horn and the chime never overlap themselves: one player is enough
        final int players = s.index >= AudioSound.hornSteam.index ? 1 : 2;
        for (int i = 0; i < players; i++) {
          final AudioPlayer p = _player('sfx ${s.name}');
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(DeviceFileSource(path, mimeType: 'audio/wav'));
          list.add(p);
        }
        _players[s] = list;
      } catch (e, st) {
        // A missing sound never stops the game.
        _report(e, st, 'load ${s.name}');
      }
    }
    _log('sounds loaded: ${_players.length}/${AudioSound.values.length} effects (lowLatency)');
    try {
      // the two loops are built off the main thread (32 kHz is plenty for them)
      final (Uint8List, Uint8List) music = await Isolate.run(() {
        final AudioSynthService s = AudioSynthService(rate: 32000);
        return (s.buildMusicClassic(), s.buildMusicPlayful());
      });
      for (final (String name, Uint8List wav) in [('music_classic', music.$1), ('music_playful', music.$2)]) {
        final AudioPlayer m = _player(name);
        await m.setReleaseMode(ReleaseMode.loop);
        await m.setVolume(0.3);
        await m.setSource(DeviceFileSource(await _write(dir, name, wav), mimeType: 'audio/wav'));
        _tracks.add(m);
      }
      _track %= _tracks.length;
      _music = _tracks[_track];
      _applyMusic();
    } catch (e, st) {
      // No music is fine (or only the first loop).
      if (_tracks.isNotEmpty) {
        _track = 0;
        _music = _tracks.first;
        _applyMusic();
      }
      _report(e, st, 'load music');
    }
    try {
      final AudioPlayer h = _player('hum');
      await h.setReleaseMode(ReleaseMode.loop);
      await h.setVolume(0.3);
      await h.setSource(DeviceFileSource(await _write(dir, 'hum', synth.buildHum()), mimeType: 'audio/wav'));
      _hum = h;
      _applyHum();
    } catch (e, st) {
      // No hum is fine.
      _report(e, st, 'load hum');
    }
    try {
      final AudioPlayer r = _player('roar');
      await r.setReleaseMode(ReleaseMode.loop);
      await r.setVolume(0.55);
      await r.setSource(DeviceFileSource(await _write(dir, 'roar', synth.buildRoar()), mimeType: 'audio/wav'));
      _roar = r;
      _applyRoar();
    } catch (e, st) {
      // No roar is fine.
      _report(e, st, 'load roar');
    }
  }

  /// A player whose native errors (MediaPlayer or SoundPool) are reported with its name.
  ///
  /// It has no position updater. By default audioplayers asks the native player for its position on every frame
  /// while it plays, and keeps asking until the sound completes. SoundPool never reports completion, so every
  /// effect that was ever played kept a per-frame platform call (and a forced frame) running forever: with dozens
  /// of players the main thread choked, the game stuttered, sounds were dropped and the end of a ride hung. The
  /// game never reads positions, so nothing polls them.
  AudioPlayer _player(String name) {
    final AudioPlayer p = AudioPlayer()..positionUpdater = null;
    p.eventStream.listen((_) {}, onError: (Object e, StackTrace? st) => _report(e, st, 'player $name'));
    return p;
  }

  /// A breadcrumb in the next Crashlytics report.
  static void _log(String message) => Diagnostics.log('audio', message);

  /// A non-fatal in Crashlytics; the game goes on without that sound.
  static void _report(Object e, StackTrace? st, String where) =>
      unawaited(Diagnostics.report(e, st, reason: 'audio: $where'));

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
    } catch (e) {
      // No voice: the chime alone is fine.
      _log('announcement: $e');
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
  void play(AudioSound sound) {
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
    _log('sfx ${sound.name}');
    p.stop().then((_) => p.resume()).catchError((Object e, StackTrace st) => _report(e, st, 'play ${sound.name}'));
  }
}
