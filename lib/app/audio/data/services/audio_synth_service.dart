import 'dart:math' as math;
import 'dart:typed_data';

import '/app/audio/domain/entities/audio_sound.dart';

enum _Wave { sine, triangle, square, sawtooth }

enum _Filter { bandpass, lowpass }

/// Synthesizes every game sound into a WAV file in memory, the same way the prototype
/// does with Web Audio (oscillators, filtered noise, exponential fades).
class AudioSynthService {
  AudioSynthService({this.rate = 44100});

  final int rate;
  final math.Random _rnd = math.Random(7);

  Uint8List build(AudioSound s) {
    final List<double> buf = List<double>.filled((rate * _length(s)).ceil(), 0);
    switch (s) {
      case AudioSound.lever:
        _noise(buf, 0, 0.06, _Filter.bandpass, 2600, 1.2, 0.35);
        _noise(buf, 0.075, 0.09, _Filter.lowpass, 900, 0.8, 0.9);
        _tone(buf, 0.075, 140, 0.14, _Wave.sine, 0.22);
        _tone(buf, 0.075, 1870, 0.12, _Wave.triangle, 0.05);
        _tone(buf, 0.075, 2630, 0.09, _Wave.triangle, 0.035);
      case AudioSound.ding1 || AudioSound.ding2 || AudioSound.ding3 || AudioSound.ding4 || AudioSound.ding5:
        final int m = s.index - AudioSound.ding1.index;
        _tone(buf, 0, 880 + 60.0 * m, 0.25, _Wave.sine, 0.14);
        _tone(buf, 0.07, 1320 + 60.0 * m, 0.3, _Wave.sine, 0.1);
      case AudioSound.wrong:
        _tone(buf, 0, 330, 0.35, _Wave.triangle, 0.18, slide: 150);
      case AudioSound.crash:
        _tone(buf, 0, 220, 0.5, _Wave.sawtooth, 0.2, slide: 40);
      case AudioSound.express:
        for (int i = 0; i < 6; i++) {
          _tone(buf, i * 0.26, 1240, 0.12, _Wave.square, 0.07);
        }
        _tone(buf, 1.75, 392, 0.55, _Wave.sawtooth, 0.12);
        _tone(buf, 1.75, 494, 0.55, _Wave.sawtooth, 0.1);
      case AudioSound.whistle:
        _tone(buf, 0, 1500, 0.18, _Wave.sine, 0.05, slide: 1700);
      case AudioSound.banner:
        for (int i = 0; i < 3; i++) {
          _tone(buf, i * 0.09, 660.0 + 220 * i, 0.18, _Wave.triangle, 0.1);
        }
      case AudioSound.warn:
        _tone(buf, 0, 980, 0.1, _Wave.square, 0.06);
        _tone(buf, 0.17, 980, 0.1, _Wave.square, 0.06);
      case AudioSound.gift:
        for (int i = 0; i < 4; i++) {
          _tone(buf, i * 0.06, const [784.0, 988.0, 1175.0, 1568.0][i], 0.16, _Wave.sine, 0.11);
        }
      case AudioSound.rocket:
        _tone(buf, 0, 180, 0.7, _Wave.sawtooth, 0.1, slide: 900);
        _noise(buf, 0, 0.6, _Filter.bandpass, 1800, 0.7, 0.12);
      case AudioSound.horn:
        for (final (double, double) b in [(0.0, 0.22), (0.32, 0.75)]) {
          for (final double f in [311.0, 370.0]) {
            _held(buf, b.$1, f, b.$2, 0.05);
          }
        }
      case AudioSound.trap:
        _tone(buf, 0, 520, 0.25, _Wave.square, 0.08, slide: 180);
      case AudioSound.shield:
        for (int i = 0; i < 3; i++) {
          final double f = const [523.0, 659.0, 784.0][i];
          _tone(buf, i * 0.07, f, 0.3, _Wave.triangle, 0.09, slide: f * 1.5);
        }
      case AudioSound.shieldPop:
        _tone(buf, 0, 1400, 0.3, _Wave.sine, 0.1, slide: 500);
        _noise(buf, 0, 0.25, _Filter.bandpass, 3000, 0.7, 0.08);
      case AudioSound.slow:
        _tone(buf, 0, 700, 0.9, _Wave.sine, 0.1, slide: 220);
        _tone(buf, 0, 705, 0.9, _Wave.triangle, 0.05, slide: 224);
      case AudioSound.carJoin:
        for (int i = 0; i < 4; i++) {
          _tone(buf, i * 0.07, const [392.0, 523.0, 659.0, 784.0][i], 0.14, _Wave.triangle, 0.1);
        }
        _tone(buf, 0, 1100, 0.08, _Wave.square, 0.04);
      case AudioSound.carLeft:
        _tone(buf, 0, 600, 0.25, _Wave.triangle, 0.08, slide: 300);
      case AudioSound.boost:
        _tone(buf, 0, 260, 0.35, _Wave.sawtooth, 0.07, slide: 620);
        _tone(buf, 0, 520, 0.2, _Wave.triangle, 0.05, slide: 900);
      case AudioSound.tick:
        _tone(buf, 0, 1900, 0.04, _Wave.square, 0.025);
      case AudioSound.magnet:
        for (int i = 0; i < 3; i++) {
          _tone(buf, i * 0.12, 300, 0.2, _Wave.square, 0.05, slide: 600);
        }
      case AudioSound.combo2 || AudioSound.combo3 || AudioSound.combo4 || AudioSound.combo5:
        final int m = s.index - AudioSound.combo2.index;
        for (int i = 0; i < 4; i++) {
          final int semi = const [0, 4, 7, 12][i] + 2 * m;
          _tone(buf, i * 0.055, 523 * math.pow(2, semi / 12).toDouble(), 0.14, _Wave.triangle, 0.09);
        }
      case AudioSound.comboLost:
        _tone(buf, 0, 620, 0.4, _Wave.triangle, 0.08, slide: 260);
      case AudioSound.fanfare:
        const List<(double, double)> notes = [
          (523, 0),
          (659, 0.12),
          (784, 0.24),
          (1047, 0.38),
          (784, 0.56),
          (1047, 0.68),
        ];
        for (int i = 0; i < notes.length; i++) {
          final double d = i > 3 ? 0.5 : 0.18;
          _tone(buf, notes[i].$2, notes[i].$1, d, _Wave.triangle, 0.12);
          _tone(buf, notes[i].$2, notes[i].$1 / 2, d, _Wave.sine, 0.06);
        }
      case AudioSound.hornSteam:
        // two chuffs, then a whistle with a little vibrato
        _noise(buf, 0, 0.13, _Filter.bandpass, 900, 0.9, 0.5);
        _noise(buf, 0.17, 0.13, _Filter.bandpass, 900, 0.9, 0.5);
        _blast(buf, 0.36, 0.55, [740, 932], _Wave.triangle, 0.05, vibrato: 6);
        _blast(buf, 0.36, 0.55, [1480], _Wave.sine, 0.025, vibrato: 6);
      case AudioSound.hornDiesel:
        _blast(buf, 0, 0.95, [147, 175, 220], _Wave.sawtooth, 0.04, attack: 0.06);
      case AudioSound.hornElectric:
        _blast(buf, 0, 0.32, [440], _Wave.square, 0.03);
        _blast(buf, 0.36, 0.42, [554], _Wave.square, 0.03);
      case AudioSound.hornSoko:
        _blast(buf, 0, 0.35, [466], _Wave.square, 0.03);
        _blast(buf, 0.4, 0.5, [587], _Wave.square, 0.03);
      case AudioSound.hornNight:
        _blast(buf, 0, 1.1, [262, 330, 392], _Wave.triangle, 0.045, attack: 0.25);
      case AudioSound.hornStreamliner:
        _blast(buf, 0, 1.0, [349, 440, 523], _Wave.triangle, 0.045, attack: 0.08, vibrato: 5);
      case AudioSound.hornUsa:
        _blast(buf, 0, 1.1, [220, 277, 330], _Wave.sawtooth, 0.03, attack: 0.12, vibrato: 4);
        for (final double d in [1.25, 1.6]) {
          _tone(buf, d, 1245, 0.6, _Wave.sine, 0.07);
          _tone(buf, d, 2490, 0.3, _Wave.sine, 0.02);
        }
      case AudioSound.hornSwiss:
        _blast(buf, 0, 0.45, [392, 523], _Wave.triangle, 0.05, attack: 0.06, vibrato: 3);
        _blast(buf, 0.5, 0.7, [440, 587], _Wave.triangle, 0.05, attack: 0.06, vibrato: 3);
      case AudioSound.hornAustrian:
        _blast(buf, 0, 0.3, [415], _Wave.square, 0.03);
        _blast(buf, 0.35, 0.55, [523], _Wave.square, 0.03);
      case AudioSound.hornGerman:
        _blast(buf, 0, 0.3, [370], _Wave.square, 0.03);
        _blast(buf, 0.35, 0.55, [440], _Wave.square, 0.03);
      case AudioSound.hornItalian:
        _blast(buf, 0, 0.22, [494, 659], _Wave.square, 0.025);
        _blast(buf, 0.28, 0.45, [494, 659], _Wave.square, 0.025);
      case AudioSound.hornTurkey:
        _blast(buf, 0, 0.28, [440, 554], _Wave.triangle, 0.045);
        _blast(buf, 0.33, 0.55, [494, 622], _Wave.triangle, 0.045);
      case AudioSound.hornKorea:
        _blast(buf, 0, 0.3, [523], _Wave.triangle, 0.05);
        _blast(buf, 0.34, 0.5, [659], _Wave.triangle, 0.05);
      case AudioSound.hornSpain:
        _blast(buf, 0, 0.35, [349, 440], _Wave.square, 0.025);
        _blast(buf, 0.42, 0.55, [330, 415], _Wave.square, 0.025);
      case AudioSound.hornFrench:
        _blast(buf, 0, 0.4, [392], _Wave.triangle, 0.05, attack: 0.03);
        _blast(buf, 0.45, 0.6, [330], _Wave.triangle, 0.05, attack: 0.03);
      case AudioSound.hornBullet:
        _blast(buf, 0, 0.18, [988, 1175], _Wave.triangle, 0.05, attack: 0.015);
        _blast(buf, 0.24, 0.5, [988, 1175], _Wave.triangle, 0.05, attack: 0.015);
      case AudioSound.hornChina:
        _blast(buf, 0, 1.2, [330, 392], _Wave.sawtooth, 0.035, attack: 0.05);
      case AudioSound.hornMaglev:
        for (int i = 0; i < 4; i++) {
          _tone(buf, i * 0.09, const [880.0, 1109.0, 1319.0, 1760.0][i], 0.35, _Wave.sine, 0.08);
        }
        _noise(buf, 0, 0.9, _Filter.bandpass, 700, 0.4, 0.25);
      case AudioSound.hornGold:
        const List<(double, double)> gold = [(523, 0), (659, 0.13), (784, 0.26), (1047, 0.42)];
        for (int i = 0; i < gold.length; i++) {
          _blast(buf, gold[i].$2, i == 3 ? 0.6 : 0.16, [gold[i].$1, gold[i].$1 / 2], _Wave.sawtooth, 0.03);
        }
      case AudioSound.stationChime:
        for (final (double, double) c in const [(659.0, 0.0), (523.0, 0.32), (784.0, 0.64)]) {
          _tone(buf, c.$2, c.$1, 0.6, _Wave.sine, 0.09);
          _tone(buf, c.$2, c.$1 * 2, 0.4, _Wave.sine, 0.025);
        }
    }
    return _wav(buf);
  }

  double _length(AudioSound s) => switch (s) {
    AudioSound.lever => 0.25,
    AudioSound.wrong => 0.4,
    AudioSound.crash => 0.55,
    AudioSound.express => 2.35,
    AudioSound.whistle => 0.2,
    AudioSound.banner => 0.4,
    AudioSound.warn => 0.3,
    AudioSound.rocket => 0.75,
    AudioSound.horn => 1.15,
    AudioSound.slow => 0.95,
    AudioSound.magnet => 0.5,
    AudioSound.carJoin => 0.5,
    AudioSound.comboLost => 0.45,
    AudioSound.fanfare => 1.25,
    AudioSound.tick => 0.1,
    AudioSound.hornSteam => 0.95,
    AudioSound.hornDiesel || AudioSound.hornNight || AudioSound.hornStreamliner || AudioSound.hornChina => 1.25,
    AudioSound.hornUsa => 2.25,
    AudioSound.hornElectric || AudioSound.hornSoko || AudioSound.hornAustrian || AudioSound.hornGerman => 0.95,
    AudioSound.hornSwiss || AudioSound.hornFrench || AudioSound.hornSpain => 1.25,
    AudioSound.hornTurkey || AudioSound.hornKorea => 1.0,
    AudioSound.hornItalian || AudioSound.hornBullet => 0.8,
    AudioSound.hornMaglev => 1.0,
    AudioSound.hornGold => 1.1,
    AudioSound.stationChime => 1.3,
    _ => 0.4,
  };

  /// The first background music, one seamless 18 s loop: C – G – Am – F, 104 bpm, bass on the beats, a soft arpeggio
  /// in eighths, a quiet shaker, and a short tune on the second round (same as the prototype).
  Uint8List buildMusicClassic() {
    const double e = 60 / 104 / 2;
    const List<List<int>> chords = [
      [48, 52, 55],
      [43, 47, 50],
      [45, 48, 52],
      [41, 45, 48],
    ];
    const List<int> arp = [0, 1, 2, 1, 0, 2, 1, 2];
    const List<int> tune = [72, 74, 76, 79, 76, 74, 72, 67];
    double hz(int m) => 440 * math.pow(2, (m - 69) / 12).toDouble();
    final List<double> buf = List<double>.filled((rate * e * 64).round(), 0);
    for (int step = 0; step < 64; step++) {
      final int bar = (step ~/ 8) % 4;
      final int k = step % 8;
      final List<int> ch = chords[bar];
      final double t = step * e;
      if (k % 4 == 0) {
        _tone(buf, t, hz(ch[0] - 12), e * 3.6, _Wave.triangle, 0.16);
      }
      if (k == 6) {
        _tone(buf, t, hz(ch[0] - 5), e * 1.6, _Wave.triangle, 0.1);
      }
      _tone(buf, t, hz(ch[arp[k]] + 12), e * 0.9, _Wave.triangle, 0.07);
      if (k.isOdd) {
        _noise(buf, t, 0.05, _Filter.bandpass, 6000, 0.8, 0.05);
      }
      if (step >= 32 && k.isEven) {
        _tone(buf, t, hz(tune[(bar * 2 + k ~/ 2) % 8]), e * 1.8, _Wave.sine, 0.08);
      }
    }
    return _wav(buf);
  }

  /// The playful background music, one seamless loop of about 50 s in three 8-bar parts, 116 bpm, bouncy and cheerful: an
  /// "oom-pah" bass with chord stabs on the off-beats, the bright arpeggio and shaker of the first version, and a
  /// skipping bell tune. A: C – Am – F – G twice with the tune; B: F – G – Em – Am – F – G – C – C with a second
  /// tune; C: the arpeggio alone for four bars, then the first tune over C – Am – Dm – G. Tails past the end wrap
  /// to the start, so the loop has no seam.
  Uint8List buildMusicPlayful() {
    const double e = 60 / 116 / 2;
    const List<int> c = [48, 52, 55];
    const List<int> am = [45, 48, 52];
    const List<int> f = [41, 45, 48];
    const List<int> g = [43, 47, 50];
    const List<int> em = [40, 43, 47];
    const List<int> dm = [38, 41, 45];
    const List<List<int>> chords = [
      c, am, f, g, c, am, f, g, //
      f, g, em, am, f, g, c, c, //
      c, am, f, g, c, am, dm, g,
    ];
    // (eighth in the 4-bar phrase, MIDI note, length in eighths)
    const List<(int, int, int)> tuneA1 = [
      (0, 72, 1), (1, 76, 1), (2, 79, 2), (4, 76, 1), (6, 79, 2), //
      (8, 81, 1), (9, 79, 1), (10, 76, 2), (12, 72, 1), (14, 76, 2),
      (16, 77, 1), (17, 76, 1), (18, 77, 1), (19, 81, 2), (22, 79, 1), (23, 77, 1),
      (24, 79, 3), (27, 74, 1), (28, 71, 2), (30, 74, 2),
    ];
    const List<(int, int, int)> tuneA2 = [
      (0, 72, 1), (1, 76, 1), (2, 79, 2), (4, 84, 2), (6, 83, 1), (7, 81, 1), //
      (8, 81, 2), (10, 76, 1), (11, 79, 1), (12, 81, 2), (14, 76, 2),
      (16, 77, 1), (18, 81, 1), (19, 84, 2), (22, 81, 1), (23, 79, 1),
      (24, 79, 2), (26, 74, 1), (27, 77, 1), (28, 76, 4),
    ];
    const List<(int, int, int)> tuneB1 = [
      (0, 69, 2), (2, 72, 1), (3, 77, 3), (6, 76, 1), (7, 74, 1), //
      (8, 74, 2), (10, 71, 1), (11, 74, 1), (12, 79, 4),
      (16, 79, 1), (17, 76, 1), (18, 71, 2), (20, 76, 2), (22, 79, 2),
      (24, 81, 3), (27, 79, 1), (28, 76, 4),
    ];
    const List<(int, int, int)> tuneB2 = [
      (0, 77, 1), (1, 76, 1), (2, 77, 1), (3, 81, 3), (6, 77, 2), //
      (8, 79, 1), (9, 77, 1), (10, 79, 1), (11, 83, 3), (14, 79, 2),
      (16, 84, 2), (18, 79, 1), (19, 76, 1), (20, 72, 2), (22, 76, 2),
      (24, 79, 2), (26, 72, 2), (28, 72, 2),
    ];
    // a phrase per 4 bars; null = no tune
    const List<List<(int, int, int)>?> phrases = [tuneA1, tuneA2, tuneB1, tuneB2, null, tuneA1];
    const List<int> arp = [0, 1, 2, 1, 0, 2, 1, 2];
    double hz(int m) => 440 * math.pow(2, (m - 69) / 12).toDouble();
    final int bars = chords.length;
    final int len = (rate * e * 8 * bars).round();
    // two extra seconds for the tails, added back onto the start at the end
    final List<double> buf = List<double>.filled(len + rate * 2, 0);
    for (int bar = 0; bar < bars; bar++) {
      final List<int> ch = chords[bar];
      final double t0 = bar * 8 * e;
      final bool partB = bar >= 8 && bar < 16;
      for (int k = 0; k < 8; k++) {
        final double t = t0 + k * e;
        // oom-pah: root on 1, fifth on 3, short and bouncy
        if (k == 0 || k == 4) {
          _tone(buf, t, hz((k == 0 ? ch[0] : ch[0] + 7) - 12), e * 1.4, _Wave.triangle, 0.17);
        }
        // chord stabs on the off-beats
        if (k == 2 || k == 6) {
          for (final int m in ch) {
            _tone(buf, t, hz(m + 12), e * 0.7, _Wave.triangle, 0.03);
          }
        }
        // the bright arpeggio of the first version (lighter in B, where the tune sits lower)
        _tone(buf, t, hz(ch[arp[k]] + 24), e * 0.9, _Wave.triangle, partB ? 0.035 : 0.055);
        if (k.isOdd) {
          _noise(buf, t, 0.045, _Filter.bandpass, 6500, 0.8, 0.035);
        }
      }
      final List<(int, int, int)>? tune = phrases[bar ~/ 4];
      if (tune != null) {
        final int phraseStep = (bar % 4) * 8;
        for (final (int, int, int) n in tune) {
          if (n.$1 >= phraseStep && n.$1 < phraseStep + 8) {
            // a little bell: sine with a touch of its octave, quick fade
            _pluck(buf, t0 + (n.$1 - phraseStep) * e, hz(n.$2), e * (n.$3 + 1.2), 0.085, harmonic: 0.3);
          }
        }
      }
    }
    for (int i = len; i < buf.length; i++) {
      buf[i - len] += buf[i];
    }
    // a light low-pass (about 6 kHz) takes the edge off the triangles; run twice so it settles across the loop
    final double a = 1 - math.exp(-2 * math.pi * 6000 / rate);
    double y = 0;
    final List<double> out = List<double>.filled(len, 0);
    for (int pass = 0; pass < 2; pass++) {
      for (int i = 0; i < len; i++) {
        y += a * (buf[i] - y);
        out[i] = y;
      }
    }
    return _wav(out);
  }

  // A soft plucked note: sine (plus a little octave) with a 12 ms attack and an exponential fade.
  void _pluck(List<double> buf, double start, double f, double d, double vol, {double harmonic = 0}) {
    final int s0 = (start * rate).round();
    final int n = (d * rate).round();
    final double fade = math.log(0.001) / n;
    for (int i = 0; i < n && s0 + i < buf.length; i++) {
      final double tt = i / rate;
      final double w = 2 * math.pi * f * tt;
      final double v = math.sin(w) + harmonic * math.sin(2 * w);
      buf[s0 + i] += v * vol * math.min(1, tt / 0.012) * math.exp(fade * i);
    }
  }

  /// The maglev's electric hum while it rides, one seamless 2 s loop: a soft low buzz (98 Hz), its fifth and a high
  /// whine that wobble slowly together (one 0.5 Hz wobble per loop, so the end meets the start).
  Uint8List buildHum() {
    const double d = 2;
    final List<double> buf = List<double>.filled((rate * d).round(), 0);
    final List<double> phase = [0, 0, 0];
    for (int i = 0; i < buf.length; i++) {
      final double t = i / rate;
      final double wobble = math.sin(2 * math.pi * 0.5 * t);
      phase[0] += (98 + 6 * wobble) / rate;
      phase[1] += 147 / rate;
      phase[2] += (392 + 6 * wobble) / rate;
      final double p0 = phase[0] - phase[0].floorToDouble();
      final double saw = 0.3 * (2 * p0 - 1) + 0.7 * (1 - 4 * (p0 - 0.5).abs());
      buf[i] = 0.35 * saw + 0.5 * math.sin(2 * math.pi * phase[1]) + 0.12 * math.sin(2 * math.pi * phase[2]);
      buf[i] *= 0.5 * (0.9 + 0.1 * wobble);
    }
    return _wav(buf);
  }

  /// The roar of a rocket, one seamless 2 s loop: rushing wind (noise with the highs taken off) that flutters like a
  /// flame, a deep rumble under it and a thin high whine. Every wobble fits the loop a whole number of times, and
  /// the noise is faded from its own tail into its start, so the end meets the start.
  Uint8List buildRoar() {
    const double d = 2;
    final int n = (rate * d).round();
    final int cross = (rate * 0.25).round();
    // wind: white noise through two soft low-pass steps
    final List<double> wind = List<double>.filled(n + cross, 0);
    double a = 0;
    double b = 0;
    for (int i = 0; i < wind.length; i++) {
      a += 0.16 * ((_rnd.nextDouble() * 2 - 1) - a);
      b += 0.3 * (a - b);
      wind[i] = b;
    }
    final List<double> buf = List<double>.filled(n, 0);
    for (int i = 0; i < n; i++) {
      final double t = i / rate;
      final double k = i < cross ? i / cross : 1;
      final double air = wind[i] * k + (i < cross ? wind[n + i] * (1 - k) : 0);
      final double flutter = 0.72 + 0.2 * math.sin(2 * math.pi * 9 * t) + 0.08 * math.sin(2 * math.pi * 23 * t);
      final double rumble = math.sin(2 * math.pi * 55 * t) + 0.5 * math.sin(2 * math.pi * 82.5 * t);
      final double whine = math.sin(2 * math.pi * 1320 * t + 2.5 * math.sin(2 * math.pi * 3 * t));
      buf[i] = 3.2 * air * flutter + 0.16 * rumble * (0.85 + 0.15 * math.sin(2 * math.pi * 4 * t)) + 0.035 * whine;
    }
    return _wav(buf);
  }

  // Held note (flat, short attack and release) with a soft sawtooth+triangle mix, for the horn.
  void _held(List<double> buf, double start, double f, double d, double vol) {
    final int s0 = (start * rate).round();
    final int n = (d * rate).round();
    double phase = 0;
    for (int i = 0; i < n && s0 + i < buf.length; i++) {
      phase += f / rate;
      final double p = phase - phase.floorToDouble();
      final double v = 0.35 * (2 * p - 1) + 0.65 * (1 - 4 * (p - 0.5).abs());
      final double tt = i / rate;
      final double env = math.min(1, math.min(tt / 0.04, (d - tt) / 0.08));
      buf[s0 + i] += v * vol * env;
    }
  }

  // A horn blast: [freqs] held together with a soft attack and release (and an optional vibrato in Hz).
  void _blast(
    List<double> buf,
    double start,
    double d,
    List<double> freqs,
    _Wave wave,
    double vol, {
    double attack = 0.02,
    double vibrato = 0,
  }) {
    final int s0 = (start * rate).round();
    final int n = (d * rate).round();
    for (final double f in freqs) {
      double phase = 0;
      for (int i = 0; i < n && s0 + i < buf.length; i++) {
        final double tt = i / rate;
        final double freq = vibrato > 0 ? f * (1 + 0.012 * math.sin(2 * math.pi * vibrato * tt)) : f;
        phase += freq / rate;
        final double p = phase - phase.floorToDouble();
        // the sharp waves are mixed with a triangle so they stay soft
        final double raw = switch (wave) {
          _Wave.sine => math.sin(2 * math.pi * p),
          _Wave.triangle => 1 - 4 * (p - 0.5).abs(),
          _Wave.square => 0.5 * (p < 0.5 ? 1 : -1) + 0.5 * (1 - 4 * (p - 0.5).abs()),
          _Wave.sawtooth => 0.4 * (2 * p - 1) + 0.6 * (1 - 4 * (p - 0.5).abs()),
        };
        final double env = math.min(1, math.min(tt / attack, (d - tt) / 0.08));
        buf[s0 + i] += raw * vol * env;
      }
    }
  }

  // Oscillator with an exponential fade from [vol] to 0.001, optional exponential pitch slide.
  void _tone(List<double> buf, double start, double f, double d, _Wave wave, double vol, {double? slide}) {
    final int s0 = (start * rate).round();
    final int n = (d * rate).round();
    double phase = 0;
    for (int i = 0; i < n && s0 + i < buf.length; i++) {
      final double t = i / n;
      final double freq = slide == null ? f : f * math.pow(slide / f, t);
      phase += freq / rate;
      final double p = phase - phase.floorToDouble();
      final double v = switch (wave) {
        _Wave.sine => math.sin(2 * math.pi * p),
        _Wave.triangle => 1 - 4 * (p - 0.5).abs(),
        _Wave.square => p < 0.5 ? 1 : -1,
        _Wave.sawtooth => 2 * p - 1,
      };
      buf[s0 + i] += v * vol * math.pow(0.001 / vol, t);
    }
  }

  // Noise burst fading out, through a biquad filter (RBJ cookbook).
  void _noise(List<double> buf, double start, double d, _Filter type, double freq, double q, double vol) {
    final int s0 = (start * rate).round();
    final int n = math.max(1, (d * rate).round());
    final double w0 = 2 * math.pi * freq / rate;
    final double alpha = math.sin(w0) / (2 * q);
    final double cosw = math.cos(w0);
    final double b0;
    final double b1;
    final double b2;
    if (type == _Filter.bandpass) {
      b0 = alpha;
      b1 = 0;
      b2 = -alpha;
    } else {
      b0 = (1 - cosw) / 2;
      b1 = 1 - cosw;
      b2 = (1 - cosw) / 2;
    }
    final double a0 = 1 + alpha;
    final double a1 = -2 * cosw;
    final double a2 = 1 - alpha;
    double x1 = 0;
    double x2 = 0;
    double y1 = 0;
    double y2 = 0;
    for (int i = 0; i < n && s0 + i < buf.length; i++) {
      final double x = (_rnd.nextDouble() * 2 - 1) * math.pow(1 - i / n, 2);
      final double y = (b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2) / a0;
      x2 = x1;
      x1 = x;
      y2 = y1;
      y1 = y;
      buf[s0 + i] += y * vol;
    }
  }

  Uint8List _wav(List<double> buf) {
    final int n = buf.length;
    final ByteData b = ByteData(44 + n * 2);
    void str(int o, String s) {
      for (int i = 0; i < s.length; i++) {
        b.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    b.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little);
    b.setUint16(22, 1, Endian.little);
    b.setUint32(24, rate, Endian.little);
    b.setUint32(28, rate * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    str(36, 'data');
    b.setUint32(40, n * 2, Endian.little);
    for (int i = 0; i < n; i++) {
      b.setInt16(44 + i * 2, (buf[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
    }
    return b.buffer.asUint8List();
  }
}
