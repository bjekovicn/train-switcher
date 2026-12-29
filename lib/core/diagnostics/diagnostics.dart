import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// What the app was doing when something went wrong, for Crashlytics.
///
/// Everything here is cheap enough to call every frame: a breadcrumb or a key only changes memory in Dart. Every
/// [_flushEvery] the new breadcrumbs go to Crashlytics as one log call and the keys that changed as custom keys,
/// so a native crash or an ANR also carries the last state. A report ([report]) flushes first and adds the live
/// scene and the last breadcrumbs to the report itself.
///
/// The same problem is sent at most [_maxPerIssue] times per session (an error thrown while painting would
/// otherwise go out 60 times a second and itself freeze the game); later ones are only counted.
abstract final class Diagnostics {
  static FirebaseCrashlytics? _crashlytics;
  static final Stopwatch _clock = Stopwatch()..start();

  /// The last breadcrumbs, newest last; [_pending] are the ones Crashlytics does not have yet.
  static final ListQueue<String> _trail = ListQueue();
  static final List<String> _pending = [];
  static const int _trailSize = 60;

  static final Map<String, Object> _keys = {};
  static final Map<String, Object> _sent = {};

  /// Live values of the current scene (for example the ride: speed, score, junction), read only when needed.
  static Map<String, Object> Function()? _scene;
  static String _sceneName = '';

  static final Map<String, int> _issues = {};
  static const int _maxPerIssue = 3;
  static const Duration _flushEvery = Duration(seconds: 10);
  static Timer? _timer;

  static int _peakRssMb = 0;
  static bool _memoryReported = false;

  /// Resident memory above this is reported once per session (a leak shows as a steady climb in `rss_mb`).
  static const int _highMemoryMb = 900;

  /// Starts sending to [crashlytics]; without it (no Firebase, debug on a desktop) everything is only printed.
  static void start(FirebaseCrashlytics? crashlytics) {
    _crashlytics = crashlytics;
    _timer?.cancel();
    _timer = Timer.periodic(_flushEvery, (_) => _flush());
  }

  static Duration get uptime => _clock.elapsed;

  /// A breadcrumb: "[area] message", with the seconds since the app started.
  static void log(String area, String message) {
    // ignore: avoid_print
    print('CRUMB $area: $message');
    final String line = '${(_clock.elapsedMilliseconds / 1000).toStringAsFixed(1)}s $area: $message';
    _trail.addLast(line);
    if (_trail.length > _trailSize) {
      _trail.removeFirst();
    }
    _pending.add(line);
    if (_pending.length > _trailSize) {
      _pending.removeAt(0);
    }
    if (_crashlytics == null && kDebugMode) {
      debugPrint(line);
    }
  }

  /// A custom key; it goes to Crashlytics with the next flush, only if it changed.
  static void setKey(String key, Object value) => _keys[key] = value;

  /// The scene that is on now and how to read its live values; null when it is gone.
  static void scene(String name, Map<String, Object> Function()? values) {
    _sceneName = values == null ? '' : name;
    _scene = values;
    if (values == null) {
      for (final String k in _keys.keys.where((k) => k.startsWith('scene_')).toList()) {
        _keys[k] = '-';
      }
    }
  }

  /// The live scene values as text ("ride: kmh=230 score=1840 ...").
  static String sceneText() {
    final Map<String, Object>? v = _readScene();
    if (v == null) {
      return 'no scene';
    }
    return '$_sceneName: ${v.entries.map((e) => '${e.key}=${e.value}').join(' ')}';
  }

  static Map<String, Object>? _readScene() {
    try {
      return _scene?.call();
    } catch (_) {
      return null;
    }
  }

  /// The last [n] breadcrumbs, oldest first.
  static List<String> recent([int n = 25]) => _trail.skip(_trail.length > n ? _trail.length - n : 0).toList();

  /// Sends [error] as a Crashlytics report (non-fatal unless [fatal]) with the scene and the last breadcrumbs.
  /// [issue] groups repeats of the same problem; by default the reason and the error's type.
  static Future<void> report(
    Object error,
    StackTrace? stack, {
    required String reason,
    bool fatal = false,
    String? issue,
    List<String> info = const [],
  }) async {
    final String id = issue ?? '$reason ${error.runtimeType}';
    final int n = (_issues[id] ?? 0) + 1;
    _issues[id] = n;
    log('report', '$reason: ${_short(error)}${n > 1 ? ' (x$n)' : ''}');
    if (n > _maxPerIssue) {
      setKey('repeats_${_keyName(id)}', n);
      return;
    }
    final FirebaseCrashlytics? c = _crashlytics;
    if (c == null) {
      debugPrint('report ($reason): $error\n${sceneText()}');
      return;
    }
    try {
      await _flush();
      await c.recordError(
        error,
        stack,
        reason: reason,
        fatal: fatal,
        information: [...info, sceneText(), 'recent:', ...recent()],
      );
    } catch (_) {
      // reporting must never break the game
    }
  }

  /// An error the framework caught (build, layout, paint, gestures, image decoding).
  static Future<void> flutterError(FlutterErrorDetails details, {required bool fatal}) async {
    final String where = details.library ?? 'flutter';
    final String id = 'flutter $where ${details.exception.runtimeType}';
    final int n = (_issues[id] ?? 0) + 1;
    _issues[id] = n;
    log('report', 'flutter ($where): ${_short(details.exception)}${n > 1 ? ' (x$n)' : ''}');
    if (n > _maxPerIssue) {
      setKey('repeats_${_keyName(id)}', n);
      return;
    }
    final FirebaseCrashlytics? c = _crashlytics;
    if (c == null) {
      FlutterError.presentError(details);
      return;
    }
    try {
      await _flush();
      await c.recordFlutterError(
        details.copyWith(
          informationCollector: () => [
            ...?details.informationCollector?.call(),
            DiagnosticsNode.message(sceneText()),
            for (final String line in recent()) DiagnosticsNode.message(line),
          ],
        ),
        fatal: fatal,
      );
    } catch (_) {}
  }

  /// Memory and image cache in the keys; a report once if memory is very high.
  static void _sampleMemory() {
    try {
      final int rss = ProcessInfo.currentRss ~/ (1024 * 1024);
      if (rss > _peakRssMb) {
        _peakRssMb = rss;
      }
      setKey('rss_mb', rss);
      setKey('rss_peak_mb', _peakRssMb);
      final ImageCache cache = PaintingBinding.instance.imageCache;
      setKey('image_cache_mb', cache.currentSizeBytes ~/ (1024 * 1024));
      if (rss >= _highMemoryMb && !_memoryReported) {
        _memoryReported = true;
        unawaited(
          report(
            HighMemory(rss),
            StackTrace.current,
            reason: 'memory: $rss MB',
            issue: 'memory',
            info: ['uptime ${uptime.inMinutes} min', 'image cache ${cache.currentSize} images'],
          ),
        );
      }
    } catch (_) {}
  }

  static Future<void> _flush() async {
    _sampleMemory();
    final Map<String, Object>? live = _readScene();
    if (live != null) {
      live.forEach((k, v) => _keys['scene_$k'] = v);
    }
    _keys['scene'] = _sceneName.isEmpty ? '-' : _sceneName;
    _keys['uptime_s'] = _clock.elapsed.inSeconds;
    final FirebaseCrashlytics? c = _crashlytics;
    if (c == null) {
      _pending.clear();
      return;
    }
    try {
      if (_pending.isNotEmpty) {
        final String text = _pending.join('\n');
        _pending.clear();
        await c.log(text);
      }
      for (final MapEntry<String, Object> e in _keys.entries) {
        if (_sent[e.key] != e.value) {
          _sent[e.key] = e.value;
          await c.setCustomKey(e.key, e.value);
        }
      }
    } catch (_) {}
  }

  static String _short(Object e) {
    final String s = e.toString().replaceAll('\n', ' ');
    return s.length > 160 ? '${s.substring(0, 160)}…' : s;
  }

  static String _keyName(String id) {
    final String k = id.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');
    return k.length > 40 ? k.substring(0, 40) : k;
  }
}

/// The app uses a lot of memory (a possible leak); reported once per session.
class HighMemory implements Exception {
  const HighMemory(this.mb);

  final int mb;

  @override
  String toString() => 'High memory: $mb MB resident';
}
