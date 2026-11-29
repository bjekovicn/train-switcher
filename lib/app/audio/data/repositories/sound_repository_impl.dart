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
  bool _muted = false;

  @override
  set muted(bool value) => _muted = value;

  @override
  Future<void> init() => _ready ??= _load();

  Future<void> _load() async {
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
  }

  @override
  void play(GameSound sound) {
    if (_muted) {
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
