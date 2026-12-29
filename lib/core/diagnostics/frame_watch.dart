import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '/core/diagnostics/diagnostics.dart';

/// Watches how smoothly the app runs and reports to Crashlytics (through [Diagnostics]) when it does not:
///
/// * a frozen frame (one frame of [frozenMs] or more), with whether the UI thread (Dart: game logic, layout,
///   building the picture) or the raster thread (GPU: drawing it) took the time;
/// * a burst of stutter ([burstFrames] visibly slow frames within [burstWindow]);
/// * a stall of the main isolate (a timer that should tick every [_tickEvery] comes [stallMs] late), which also
///   catches a hang that never produces a frame.
///
/// Every report carries the scene (for example speed, score and junction in a ride) and the last breadcrumbs.
/// It costs almost nothing: the engine hands over frame timings in batches, and the watchdog is one timer.
abstract final class FrameWatch {
  static const double frozenMs = 700;
  static const int burstFrames = 20;
  static const Duration burstWindow = Duration(seconds: 5);
  static const double stallMs = 2000;

  /// A frame counts as slow when it missed a vsync and took longer than this: on a 120 Hz screen a frame of 17 ms is
  /// still 60 a second, which nobody sees.
  static const double visibleMs = 34;

  /// While the app starts (first pictures, sounds, ads, sign-in) slow and frozen frames are only breadcrumbs; every
  /// start had them and they hid the real ones. A stall is always reported.
  static const Duration startup = Duration(seconds: 10);

  /// After the app comes back (a full-screen ad closed, a dialog of the phone, another app) the first frames still wait
  /// for Android.
  static const Duration _afterReturn = Duration(seconds: 2);
  static const Duration _tickEvery = Duration(milliseconds: 250);

  /// Of each kind at most this many reports per session, and a burst at most once a minute.
  static const int _maxReports = 3;
  static const Duration _burstPause = Duration(minutes: 1);

  static bool _started = false;
  static AppLifecycleState? _state = AppLifecycleState.resumed;
  static final Stopwatch _clock = Stopwatch();
  static Duration _lastTick = Duration.zero;
  // ignore: unused_field
  static Timer? _timer;
  // ignore: unused_field
  static AppLifecycleListener? _lifecycle;

  // the section (a ride, a menu) the counters belong to
  static String _section = 'app';
  static int _frames = 0;
  static int _slow = 0;

  // what took the slow frames most of their time
  static int _slowBuild = 0;
  static int _slowRaster = 0;
  static int _slowWaiting = 0;
  static int _frozen = 0;
  static double _worst = 0;
  static double _worstBuild = 0;
  static double _worstRaster = 0;

  static final ListQueue<Duration> _slowAt = ListQueue();
  static Duration? _lastBurst;
  static int _bursts = 0;
  static int _frozenReports = 0;
  static int _stallReports = 0;

  static void start() {
    if (_started) {
      return;
    }
    _started = true;
    _clock.start();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _lifecycle = AppLifecycleListener(onStateChange: _onState);
    _timer = Timer.periodic(_tickEvery, (_) => _tick());
    Diagnostics.setKey('refresh_hz', _refreshRate.round());
  }

  static double get _refreshRate {
    try {
      final double hz = PlatformDispatcher.instance.views.first.display.refreshRate;
      return hz > 0 ? hz : 60;
    } catch (_) {
      return 60;
    }
  }

  /// Starts counting frames for [name] (for example "ride"), so its summary covers only it.
  static void section(String name) {
    _section = name;
    _frames = 0;
    _slow = 0;
    _slowBuild = 0;
    _slowRaster = 0;
    _slowWaiting = 0;
    _frozen = 0;
    _worst = 0;
    _worstBuild = 0;
    _worstRaster = 0;
    _slowAt.clear();
  }

  /// "frames 5400, slow 12 (0.2%: Dart 2, drawing 9, waiting 1), frozen 0, worst 140 ms (build 120, raster 18)".
  static String summary() {
    final String pct = _frames == 0 ? '0' : (100 * _slow / _frames).toStringAsFixed(1);
    return '$_section frames $_frames, slow $_slow ($pct%: Dart $_slowBuild, drawing $_slowRaster, waiting $_slowWaiting), frozen $_frozen, worst ${_worst.round()} ms '
        '(build ${_worstBuild.round()}, raster ${_worstRaster.round()})';
  }

  static Duration _returnedAt = Duration.zero;

  // turns asked and not yet taken by Android (two can follow each other: a screen closes, the one under it asks again)
  static int _turning = 0;

  /// Something else is over the game, or was a moment ago: the player does not see its frames.
  static bool get _covered =>
      _turning > 0 ||
      _state != AppLifecycleState.resumed ||
      (_returnedAt > Duration.zero && _clock.elapsed - _returnedAt < _afterReturn);

  /// Android turns the screen between portrait and landscape: it shows its own picture of the turn, and the frames
  /// of the app wait for it, also a moment after it took the request.
  static void screenTurns({required bool turning}) {
    if (turning) {
      _turning++;
      Diagnostics.log('screen', 'turn asked');
      return;
    }
    _turning = math.max(0, _turning - 1);
    _returnedAt = _clock.elapsed;
    Diagnostics.log('screen', 'turn taken');
  }

  static void _onState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && _state != s) {
      _returnedAt = _clock.elapsed;
    }
    _state = s;
    _lastTick = _clock.elapsed;
    Diagnostics.log('app', s.name);
    Diagnostics.setKey('app_state', s.name);
  }

  static void _onTimings(List<FrameTiming> timings) {
    final double budget = 1000 / _refreshRate;
    for (final FrameTiming t in timings) {
      final double total = t.totalSpan.inMicroseconds / 1000;
      final double build = t.buildDuration.inMicroseconds / 1000;
      final double raster = t.rasterDuration.inMicroseconds / 1000;
      if (_covered) {
        _slowAt.clear();
        _crumb(total, build, raster);
        continue;
      }
      _frames++;
      if (total > _worst) {
        _worst = total;
        _worstBuild = build;
        _worstRaster = raster;
      }
      // a frame that missed at least one vsync is a visible stutter
      final double limit = math.max(budget * 2, visibleMs);
      if (total <= limit) {
        continue;
      }
      _slow++;
      final Duration now = _clock.elapsed;
      _slowAt.addLast(now);
      while (_slowAt.isNotEmpty && now - _slowAt.first > burstWindow) {
        _slowAt.removeFirst();
      }
      if (build + raster < total / 2) {
        _slowWaiting++;
      } else if (build >= raster) {
        _slowBuild++;
      } else {
        _slowRaster++;
      }
      _crumb(total, build, raster);
      if (total >= frozenMs) {
        _frozen++;
      }
      if (now < startup) {
        _slowAt.clear();
        continue;
      }
      if (total >= frozenMs) {
        _reportFrozen(total, build, raster);
      } else if (_slowAt.length >= burstFrames) {
        _slowAt.clear();
        _reportBurst(now, limit);
      }
    }
    Diagnostics.setKey('frames_slow', _slow);
    Diagnostics.setKey('frames_frozen', _frozen);
    Diagnostics.setKey('frame_worst_ms', _worst.round());
  }

  static void _crumb(double total, double build, double raster) {
    if (total >= 100) {
      Diagnostics.log('frame', '${total.round()} ms (build ${build.round()}, raster ${raster.round()})');
    }
  }

  /// A long frame whose build and raster were short waited for something else: the main thread was busy with Android or
  /// a plugin (ads, sign-in, sound), or the phone with another app.
  static String _slowest(double total, double build, double raster) => build + raster < total / 2
      ? 'waiting (main thread busy outside Dart: a plugin or Android)'
      : build >= raster
      ? 'UI thread (Dart: game logic, layout, building the picture)'
      : 'raster thread (GPU drawing)';

  static void _reportFrozen(double total, double build, double raster) {
    if (++_frozenReports > _maxReports) {
      return;
    }
    Diagnostics.report(
      FrozenFrame(total, build, raster),
      StackTrace.current,
      reason: 'performance: frozen frame',
      issue: 'frozen frame',
      info: ['slowest part: ${_slowest(total, build, raster)}', summary()],
    );
  }

  static void _reportBurst(Duration now, double limit) {
    final Duration? last = _lastBurst;
    if (_bursts >= _maxReports || (last != null && now - last < _burstPause)) {
      return;
    }
    _lastBurst = now;
    _bursts++;
    Diagnostics.report(
      JankBurst(burstFrames, burstWindow, limit),
      StackTrace.current,
      reason: 'performance: stutter',
      issue: 'stutter',
      info: ['slowest frame so far: ${_slowest(_worst, _worstBuild, _worstRaster)}', summary()],
    );
  }

  static void _tick() {
    final Duration now = _clock.elapsed;
    final double late = (now - _lastTick - _tickEvery).inMicroseconds / 1000;
    _lastTick = now;
    if (_state != AppLifecycleState.resumed || late < 700) {
      return;
    }
    Diagnostics.log('stall', 'main isolate blocked ~${late.round()} ms');
    if (late >= stallMs && ++_stallReports <= _maxReports) {
      Diagnostics.report(
        MainThreadStall(late),
        StackTrace.current,
        reason: 'performance: main thread stall',
        issue: 'stall',
        info: ['the breadcrumbs just before it show what was running', summary()],
      );
    }
  }
}

/// One frame took [totalMs] (Android calls 700 ms and more a frozen frame).
class FrozenFrame implements Exception {
  const FrozenFrame(this.totalMs, this.buildMs, this.rasterMs);

  final double totalMs;
  final double buildMs;
  final double rasterMs;

  @override
  String toString() =>
      'Frozen frame: ${totalMs.round()} ms (UI/build ${buildMs.round()} ms, raster/GPU ${rasterMs.round()} ms)';
}

/// [frames] frames missed their vsync within [window].
class JankBurst implements Exception {
  const JankBurst(this.frames, this.window, this.limitMs);

  final int frames;
  final Duration window;
  final double limitMs;

  @override
  String toString() => 'Stutter: $frames frames over ${limitMs.round()} ms within ${window.inSeconds} s';
}

/// The main isolate did not run for [ms] (no frames, no input): a hang.
class MainThreadStall implements Exception {
  const MainThreadStall(this.ms);

  final double ms;

  @override
  String toString() => 'Main thread stall: ${ms.round()} ms';
}
