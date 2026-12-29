import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '/app/audio/data/services/audio_synth_service.dart';
import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/core/diagnostics/diagnostics.dart';

/// Every sound is synthesized once at start, off the main thread, and kept in two players, so the same sound can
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
  final List<String> _trackFiles = [];
  int _track = math.Random().nextInt(2);
  static const int _maxRepairs = 3;
  int _repairs = 0;
  bool _repairing = false;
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
    final Map<String, String> files;
    try {
      files = await _build(dir.path);
    } catch (e, st) {
      // No sound files: the game runs silent.
      _report(e, st, 'build sounds');
      return;
    }
    for (final AudioSound s in AudioSound.values) {
      try {
        final List<AudioPlayer> list = [];
        // a locomotive's horn and the chime never overlap themselves: one player is enough
        final int players = s.index >= AudioSound.hornSteam.index ? 1 : 2;
        for (int i = 0; i < players; i++) {
          final AudioPlayer p = _player('sfx ${s.name}');
          await p.setPlayerMode(PlayerMode.lowLatency);
          await p.setReleaseMode(ReleaseMode.stop);
          await p.setSource(DeviceFileSource(files[s.name]!, mimeType: 'audio/wav'));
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
      _trackFiles.addAll(await _buildMusic(dir.path));
      for (int i = 0; i < _trackFiles.length; i++) {
        _tracks.add(await _loadTrack(i));
      }
    } catch (e, st) {
      // No music is fine (or only the first loop).
      _report(e, st, 'load music');
    }
    if (_tracks.isNotEmpty) {
      _track %= _tracks.length;
      _music = _tracks[_track];
      _applyMusic();
      _log('music loaded: ${_tracks.length}');
    }
    try {
      final AudioPlayer h = _player('hum');
      await h.setReleaseMode(ReleaseMode.loop);
      await h.setVolume(0.3);
      await h.setSource(DeviceFileSource(files[_humFile]!, mimeType: 'audio/wav'));
      _hum = h;
      _applyHum();
    } catch (e, st) {
      // No hum is fine.
      _report(e, st, 'load hum');
    }
  }

  /// A player whose native errors (MediaPlayer or SoundPool) are reported with its name.
  ///
  /// It has no position updater. By default audioplayers asks the native player for its position on every frame
  /// while it plays, and keeps asking until the sound completes. SoundPool never reports completion, so every
  /// effect that was ever played kept a per-frame platform call (and a forced frame) running forever: with dozens
  /// of players the main thread choked, the game stuttered, sounds were dropped and the end of a ride hung. The
  /// game never reads positions, so nothing polls them.
  AudioPlayer _player(String name, {void Function()? onError}) {
    final AudioPlayer p = AudioPlayer()..positionUpdater = null;
    p.eventStream.listen(
      (_) {},
      onError: (Object e, StackTrace? st) {
        _report(e, st, 'player $name');
        onError?.call();
      },
    );
    return p;
  }

  /// A breadcrumb in the next Crashlytics report.
  static void _log(String message) => Diagnostics.log('audio', message);

  /// A non-fatal in Crashlytics; the game goes on without that sound.
  static void _report(Object e, StackTrace? st, String where) =>
      unawaited(Diagnostics.report(e, st, reason: 'audio: $where'));

  static const String _humFile = 'hum';

  /// Synthesizes every effect and the hum and writes them to [dir], off the main thread: on a slow phone this takes
  /// seconds, just when the first ride starts. Returns the path of each by name.
  static Future<Map<String, String>> _build(String dir) => Isolate.run(() {
    final AudioSynthService synth = AudioSynthService();
    return {
      for (final AudioSound s in AudioSound.values) s.name: _write(dir, 'sfx_${s.name}', synth.build(s)),
      _humFile: _write(dir, _humFile, synth.buildHum()),
    };
  });

  /// The two music loops, also off the main thread (32 kHz is plenty for them).
  static Future<List<String>> _buildMusic(String dir) => Isolate.run(() {
    final AudioSynthService synth = AudioSynthService(rate: 32000);
    return [
      _write(dir, 'music_classic', synth.buildMusicClassic()),
      _write(dir, 'music_playful', synth.buildMusicPlayful()),
    ];
  });

  static String _write(String dir, String name, Uint8List wav) {
    final File f = File('$dir/ts_$name.wav')..writeAsBytesSync(wav, flush: true);
    return f.path;
  }

  Future<AudioPlayer> _loadTrack(int i) async {
    final AudioPlayer m = _player(const ['music_classic', 'music_playful'][i], onError: () => _repairTrack(i));
    await m.setReleaseMode(ReleaseMode.loop);
    await m.setVolume(0.3);
    await m.setSource(DeviceFileSource(_trackFiles[i], mimeType: 'audio/wav'));
    return m;
  }

  /// After an error Android's player stays silent for good (audioplayers no longer counts it as prepared), so the loop
  /// gets a new player. At most [_maxRepairs] times: a phone that cannot play it at all stays without music.
  Future<void> _repairTrack(int i) async {
    if (_repairing || _repairs >= _maxRepairs || i >= _tracks.length) {
      return;
    }
    _repairing = true;
    _repairs++;
    try {
      final AudioPlayer broken = _tracks[i];
      final AudioPlayer fresh = await _loadTrack(i);
      _tracks[i] = fresh;
      if (identical(_music, broken)) {
        _music = fresh;
        _musicPlaying = false;
        _applyMusic();
      }
      _log('music track $i repaired');
      await broken.dispose();
    } catch (e, st) {
      _report(e, st, 'repair music');
    } finally {
      _repairing = false;
    }
  }

  /// The phone's voice: `Voice.kt`, which works on its own thread and answers at once.
  static const MethodChannel _voice = MethodChannel('trainswitcher/voice');

  // Without the channel (not on Android) the chime alone is fine.
  Future<void> _askVoice(String method, [Map<String, String>? arguments]) async {
    try {
      await _voice.invokeMethod<void>(method, arguments);
    } catch (e) {
      _log('announcement: $e');
    }
  }

  @override
  void prepareAnnouncement() {
    if (_effectsOn) {
      unawaited(_askVoice('prepare'));
    }
  }

  @override
  Future<void> announce(String language, String text) async {
    if (!_effectsOn) {
      return;
    }
    _log('announcement $language');
    _announced = true;
    await _askVoice('speak', {'language': language, 'text': text});
  }

  bool _announced = false;

  @override
  void stopAnnouncement() {
    if (_announced) {
      _announced = false;
      unawaited(_askVoice('stop'));
    }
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
