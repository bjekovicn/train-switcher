import 'dart:async';
import 'dart:isolate';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/core/diagnostics/diagnostics.dart';
import '/core/diagnostics/diagnostics_observer.dart';
import '/core/diagnostics/frame_watch.dart';

/// Starts Firebase (Android only) and the diagnostics: every uncaught error (framework, async, isolate) goes to
/// Crashlytics with the scene and the last breadcrumbs, and [FrameWatch] reports frozen frames, stutter and hangs.
///
/// The game never depends on Firebase: if it fails to start, the app runs without it, the diagnostics only print,
/// and [firebaseNavigatorObservers] only keeps the breadcrumbs.
Future<void> configureFirebase() async {
  FrameWatch.start();
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    Diagnostics.start(null);
    return;
  }
  try {
    await Firebase.initializeApp();
  } catch (e) {
    Diagnostics.start(null);
    debugPrint('Firebase did not start: $e');
    return;
  }
  final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;
  // Debug runs stay out of the crash reports.
  unawaited(crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode));
  Diagnostics.start(crashlytics);
  // build, layout, paint, gestures, image decoding
  FlutterError.onError = (details) => unawaited(Diagnostics.flutterError(details, fatal: true));
  // async errors nobody awaited or caught
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(Diagnostics.report(error, stack, reason: 'uncaught', fatal: true));
    return true;
  };
  // errors outside the Flutter zone (the root isolate's own error port)
  Isolate.current.addErrorListener(
    RawReceivePort((Object? pair) {
      final List<Object?> p = pair is List<Object?> ? pair : [pair, null];
      final String? stack = p.length > 1 ? p[1]?.toString() : null;
      unawaited(
        Diagnostics.report(
          RemoteError('${p.first}', stack ?? ''),
          stack == null ? null : StackTrace.fromString(stack),
          reason: 'uncaught isolate',
          fatal: true,
        ),
      );
    }).sendPort,
  );
  _observers = [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance), DiagnosticsObserver()];
}

List<NavigatorObserver> _observers = [DiagnosticsObserver()];

/// Logs a screen view to Analytics for every route and keeps the screen in the crash breadcrumbs.
List<NavigatorObserver> get firebaseNavigatorObservers => _observers;
