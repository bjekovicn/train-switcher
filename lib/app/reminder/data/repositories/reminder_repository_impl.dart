import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '/app/analytics/domain/analytics_event.dart';
import '/app/analytics/domain/analytics_repository.dart';
import '/app/reminder/domain/reminder_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: ReminderRepository)
class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl(this._prefs, this._analytics);

  static const String _onKey = 'reminder.on';
  static const String _askedKey = 'reminder.permissionAsked';
  static const int _id = 18;
  static const int _hour = 18;
  final SharedPreferences _prefs;
  final AnalyticsRepository _analytics;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get _android => !kIsWeb && Platform.isAndroid;

  Future<void> _init() async {
    if (_ready) {
      return;
    }
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher_monochrome')),
      // a tap on the reminder while the app is running (in the background)
      onDidReceiveNotificationResponse: (_) => _analytics.log(AnalyticsEvent.appOpenSource(reminder: true)),
    );
    _ready = true;
  }

  @override
  Future<void> logLaunch() async {
    if (!_android) {
      return;
    }
    try {
      await _init();
      final NotificationAppLaunchDetails? launch = await _plugin.getNotificationAppLaunchDetails();
      _analytics.log(AnalyticsEvent.appOpenSource(reminder: launch?.didNotificationLaunchApp ?? false));
    } catch (_) {
      // measuring must never stop the game
    }
  }

  @override
  bool get on => _prefs.getBool(_onKey) ?? true;

  @override
  Future<Either<Failure, Unit>> setOn(bool on, ReminderText text) async {
    try {
      await _prefs.setBool(_onKey, on);
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.storage));
    }
    return plan(text, playedToday: false, askPermission: on);
  }

  @override
  Future<Either<Failure, Unit>> plan(
    ReminderText text, {
    required bool playedToday,
    required bool askPermission,
  }) async {
    if (!_android) {
      return right(unit);
    }
    try {
      await _init();
      await _plugin.cancel(id: _id);
      if (!on) {
        return right(unit);
      }
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (askPermission && !(_prefs.getBool(_askedKey) ?? false)) {
        await _prefs.setBool(_askedKey, true);
        await android?.requestNotificationsPermission();
      }
      // 6 PM local time today, or tomorrow when the player already played today or it is past 6 PM
      final DateTime now = DateTime.now();
      DateTime at = DateTime(now.year, now.month, now.day, _hour);
      if (playedToday || !at.isAfter(now)) {
        at = DateTime(now.year, now.month, now.day + 1, _hour);
      }
      await _plugin.zonedSchedule(
        id: _id,
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(android: AndroidNotificationDetails('daily', text.channel)),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: text.title,
        body: text.body,
      );
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.unexpected));
    }
  }
}
