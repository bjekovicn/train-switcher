import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '/app/analytics/domain/entities/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/core/diagnostics/diagnostics.dart';

@LazySingleton(as: AnalyticsRepository)
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  /// Rides started since the app was opened (`session_ride_n` on ride_start).
  int _sessionRides = 0;
  String? _rides;
  String? _streak;

  // Firebase starts on Android only and may fail; then nothing is sent.
  FirebaseAnalytics? get _fa {
    try {
      return Firebase.apps.isEmpty ? null : FirebaseAnalytics.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  void log(AnalyticsEvent event) {
    final Map<String, Object> params = event.name == 'ride_start'
        ? {...event.params, 'session_ride_n': ++_sessionRides}
        : event.params;
    final FirebaseAnalytics? fa = _fa;
    if (fa == null) {
      return;
    }
    unawaited(
      fa.logEvent(name: event.name, parameters: params).catchError((Object e) {
        Diagnostics.log('analytics', '${event.name}: $e');
      }),
    );
  }

  @override
  void setRides(int games) {
    final String b = games <= 5
        ? '1-5'
        : games <= 20
        ? '6-20'
        : games <= 100
        ? '21-100'
        : '100+';
    if (b != _rides) {
      _rides = b;
      _setProperty('rides_bucket', b);
    }
  }

  @override
  void setStreak(int days) {
    final String b = days <= 0
        ? '0'
        : days <= 2
        ? '1-2'
        : days <= 6
        ? '3-6'
        : '7+';
    if (b != _streak) {
      _streak = b;
      _setProperty('streak_bucket', b);
    }
  }

  void _setProperty(String name, String value) {
    final FirebaseAnalytics? fa = _fa;
    if (fa == null) {
      return;
    }
    unawaited(
      fa.setUserProperty(name: name, value: value).catchError((Object e) {
        debugPrint('Analytics: $e');
      }),
    );
  }
}
