import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '/app/reminder/domain/entities/reminder_text_entity.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: ReminderRepository)
class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl(this._prefs);

  static const String _onKey = 'reminder.on';
  static const String _askedKey = 'reminder.permissionAsked';
  // one id per planned reminder (at most 3); 18 was the old daily one
  static const List<int> _ids = [18, 19, 20];
  static const int _hour = 18;
  final SharedPreferences _prefs;

  // synchronous: an open is logged at the moment it happens
  final StreamController<bool> _opens = StreamController<bool>.broadcast(sync: true);
  // the days of the last plan (defaults of AppBehaviorConfig until the home screen plans), used by setOn
  List<int> _lastDays = const [3, 7, 14];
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
      onDidReceiveNotificationResponse: (_) => _opens.add(true),
    );
    _ready = true;
  }

  @override
  Stream<bool> get opens => _opens.stream;

  @override
  Future<void> checkLaunch() async {
    if (!_android) {
      return;
    }
    try {
      await _init();
      final NotificationAppLaunchDetails? launch = await _plugin.getNotificationAppLaunchDetails();
      _opens.add(launch?.didNotificationLaunchApp ?? false);
    } catch (e, st) {
      // measuring must never stop the game
      Diagnostics.report(e, st, reason: 'caught: reminder.logLaunch');
    }
  }

  @override
  bool get on => _prefs.getBool(_onKey) ?? true;

  @override
  Future<Either<Failure, Unit>> setOn(bool on, ReminderTextEntity text) async {
    try {
      await _prefs.setBool(_onKey, on);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'reminder.setOn', fallback: FailureType.storage));
    }
    return plan(text, afterDays: _lastDays, askPermission: on);
  }

  @override
  Future<Either<Failure, Unit>> plan(
    ReminderTextEntity text, {
    required List<int> afterDays,
    required bool askPermission,
  }) async {
    if (!_android) {
      return right(unit);
    }
    try {
      await _init();
      _lastDays = afterDays;
      for (final int id in _ids) {
        await _plugin.cancel(id: id);
      }
      if (!on) {
        return right(unit);
      }
      final AndroidFlutterLocalNotificationsPlugin? android = _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (askPermission && !(_prefs.getBool(_askedKey) ?? false)) {
        await _prefs.setBool(_askedKey, true);
        await android?.requestNotificationsPermission();
      }
      // 6 PM local time, the given days after today (today's visit counts as activity)
      final DateTime now = DateTime.now();
      for (int i = 0; i < afterDays.length && i < _ids.length; i++) {
        final DateTime at = DateTime(now.year, now.month, now.day + afterDays[i], _hour);
        await _plugin.zonedSchedule(
          id: _ids[i],
          scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
          notificationDetails: NotificationDetails(android: AndroidNotificationDetails('daily', text.channel)),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: text.title,
          body: text.body,
        );
      }
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'reminder.plan', fallback: FailureType.unexpected));
    }
  }
}
