import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Starts Firebase (Android only) and sends every uncaught Flutter error to Crashlytics.
///
/// The game never depends on Firebase: if it fails to start, the app runs without it, and
/// [firebaseNavigatorObservers] is empty.
Future<void> configureFirebase() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return;
  }
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase did not start: $e');
    return;
  }
  final FirebaseCrashlytics crashlytics = FirebaseCrashlytics.instance;
  // Debug runs stay out of the crash reports.
  unawaited(crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode));
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
  _observers = [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)];
}

List<NavigatorObserver> _observers = const [];

/// Logs a screen view to Analytics for every route.
List<NavigatorObserver> get firebaseNavigatorObservers => _observers;
