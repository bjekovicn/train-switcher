import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:games_services/games_services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/leaderboard/data/leaderboard_ids.dart';
import '/app/leaderboard/data/models/leaderboard_top_model.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/app/leaderboard/domain/repositories/leaderboard_repository.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: LeaderboardRepository)
class LeaderboardRepositoryImpl implements LeaderboardRepository {
  LeaderboardRepositoryImpl(this._prefs);

  static const String _pendingScoreKey = 'leaderboard.pendingScore';
  static const String _pendingKmhKey = 'leaderboard.pendingKmh';
  static const String _pendingLocoKey = 'leaderboard.pendingLoco';
  static const String _cacheKey = 'leaderboard.cache';
  final SharedPreferences _prefs;
  String? _playerId;
  late LeaderboardTopEntity? _cached = _readCache(_prefs.getString(_cacheKey));

  @override
  LeaderboardTopEntity? get cached => _cached;

  /// Android: leaderboard reads straight from Play Games, without the avatars the games_services plugin
  /// loads one by one before it answers (see `MainActivity.kt`). Sign-in and sending stay in the plugin.
  static const MethodChannel _android = MethodChannel('trainswitcher/leaderboard');

  /// No Play Games call may keep the screen waiting forever.
  static const Duration _timeout = Duration(seconds: 15);

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  bool get _isIos => !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  /// Only a real connection problem is reported as "no internet". Any other error (the games service
  /// refusing the app, for example a signing key that is not registered) is "service unavailable", and
  /// its details are logged, so a wrong setup never looks like a missing connection.
  Failure _failureOf(Object e, StackTrace stack, String where) {
    final String text = e.toString().toLowerCase();
    final bool offline =
        e is SocketException ||
        e is TimeoutException ||
        text.contains('network') ||
        text.contains('internet') ||
        text.contains('unable to resolve host') ||
        text.contains('timed out');
    final FailureType type = offline ? FailureType.network : FailureType.serviceUnavailable;
    // Play Games' error code (for example "26502: ...") goes to Crashlytics, so a setup problem on a
    // player's phone can be read in the Firebase console; offline is only a breadcrumb.
    if (!offline) {
      unawaited(Diagnostics.report(e, stack, reason: 'leaderboard: $where'));
    }
    return FailureMapper.fromException(e, stack: stack, where: 'leaderboard.$where', fallback: type);
  }

  @override
  bool get isConfigured {
    if (kIsWeb) {
      return false;
    }
    if (Platform.isAndroid) {
      return LeaderboardIds.android.isNotEmpty;
    }
    if (_isIos) {
      return LeaderboardIds.iosAllTime.isNotEmpty;
    }
    return false;
  }

  @override
  Future<Either<Failure, Unit>> signIn({bool prompt = true}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (prompt && !await _signedIn()) {
        await _askSignIn().timeout(const Duration(seconds: 30));
      }
      if (!await _signedIn()) {
        return left(const Failure(FailureType.notSignedIn));
      }
    } catch (e, st) {
      return left(_failureOf(e, st, 'signIn'));
    }
    // Neither of these may keep the leaderboard from loading: without the ID the player's row is still
    // found by [_me], and an unsent score stays pending for the next try.
    try {
      _playerId = await _currentPlayerId().timeout(_timeout);
    } catch (e) {
      Diagnostics.log('leaderboard', 'player ID: $e');
    }
    try {
      await _sendPending().timeout(_timeout);
    } catch (e) {
      Diagnostics.log('leaderboard', 'pending score: $e');
    }
    return right(unit);
  }

  /// Google's sign-in. A player who closes it (or has no games profile) is simply not signed in: the plugin reports
  /// that as an error without a message, and it must not look like a leaderboard that is down. A wrong setup in the
  /// Google console closes the same way, so it still goes to Crashlytics.
  Future<void> _askSignIn() async {
    try {
      await GamesServices.signIn();
    } on PlatformException catch (e, st) {
      if ((e.message ?? '').isNotEmpty) {
        rethrow;
      }
      unawaited(Diagnostics.report(e, st, reason: 'leaderboard: signIn'));
    }
  }

  Future<bool> _signedIn() async => _isAndroid
      ? await _android.invokeMethod<bool>('isSignedIn').timeout(_timeout) ?? false
      : await GamesServices.isSignedIn.timeout(_timeout);

  Future<String?> _currentPlayerId() =>
      _isAndroid ? _android.invokeMethod<String>('playerId') : GamesServices.getPlayerID();

  @override
  Future<Either<Failure, LeaderboardTopEntity>> top({int count = 20}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (!await _signedIn()) {
        return left(const Failure(FailureType.notSignedIn));
      }
      final List<LeaderboardEntryEntity> entries = await _topRows(count).timeout(_timeout);
      final LeaderboardEntryEntity? inList = entries.where((e) => e.isMe).firstOrNull;
      if (inList != null) {
        return right(_kept(LeaderboardTopEntity(entries: entries, me: inList)));
      }
      final LeaderboardEntryEntity? me = await _me();
      // without the player ID the own row is found by its rank and points
      final List<LeaderboardEntryEntity> marked = [
        for (final LeaderboardEntryEntity e in entries) me != null && e.rank == me.rank && e.score == me.score ? me : e,
      ];
      return right(_kept(LeaderboardTopEntity(entries: marked, me: me)));
    } catch (e, st) {
      return left(_failureOf(e, st, 'top'));
    }
  }

  /// Null when the text is missing or from an older, different format.
  static LeaderboardTopEntity? _readCache(String? text) {
    if (text == null) {
      return null;
    }
    try {
      return LeaderboardTopModel.fromJson(jsonDecode(text) as Map<String, Object?>).toEntity();
    } catch (e, st) {
      // a broken cache is only refetched, but it should never happen
      Diagnostics.report(e, st, reason: 'caught: leaderboard cache');
      return null;
    }
  }

  /// A loaded list replaces the cached one (saved only when it changed).
  LeaderboardTopEntity _kept(LeaderboardTopEntity top) {
    if (top != _cached) {
      _cached = top;
      unawaited(_prefs.setString(_cacheKey, jsonEncode(LeaderboardTopModel.fromEntity(top).toJson())));
    }
    return top;
  }

  Future<List<LeaderboardEntryEntity>> _topRows(int count) async {
    if (_isAndroid) {
      final List<Object?> rows =
          await _android.invokeListMethod<Object?>('top', {'id': LeaderboardIds.android, 'count': count}) ?? [];
      return [for (final Object? r in rows) _fromMap(r! as Map<Object?, Object?>)];
    }
    final List<LeaderboardScoreData>? rows = await GamesServices.loadLeaderboardScores(
      iOSLeaderboardID: LeaderboardIds.iosAllTime,
      scope: PlayerScope.global,
      timeScope: TimeScope.allTime,
      forceRefresh: true,
      maxResults: count,
    );
    return [
      for (final LeaderboardScoreData r in rows ?? const <LeaderboardScoreData>[])
        _entry(r, isMe: _playerId != null && r.scoreHolder.playerID == _playerId),
    ];
  }

  /// The signed-in player's own all-time best and rank; null when they have no score yet or it cannot be
  /// loaded, so the top list still shows.
  Future<LeaderboardEntryEntity?> _me() async {
    try {
      if (_isAndroid) {
        final Map<Object?, Object?>? r = await _android
            .invokeMapMethod<Object?, Object?>('me', {'id': LeaderboardIds.android})
            .timeout(_timeout);
        final LeaderboardEntryEntity? me = r == null ? null : _fromMap(r, me: true);
        return me == null || me.score <= 0 ? null : me;
      }
      final LeaderboardScoreData? r = await Leaderboards.getPlayerScoreObject(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        scope: PlayerScope.global,
        timeScope: TimeScope.allTime,
      ).timeout(_timeout);
      return r == null || r.rawScore <= 0 ? null : _entry(r, isMe: true);
    } catch (e) {
      Diagnostics.log('leaderboard', 'own score: $e');
      return null;
    }
  }

  /// A row from `MainActivity.kt`: rank, name, playerId, score, tag.
  LeaderboardEntryEntity _fromMap(Map<Object?, Object?> m, {bool me = false}) => LeaderboardEntryEntity(
    rank: (m['rank'] as num?)?.toInt() ?? 0,
    name: m['name'] as String? ?? '',
    score: (m['score'] as num?)?.toInt() ?? 0,
    topKmh: _kmhFromTag(m['tag'] as String?),
    loco: _locoFromTag(m['tag'] as String?),
    isMe: me || (_playerId != null && m['playerId'] == _playerId),
  );

  LeaderboardEntryEntity _entry(LeaderboardScoreData r, {required bool isMe}) => LeaderboardEntryEntity(
    rank: r.rank,
    name: r.scoreHolder.displayName,
    score: r.rawScore,
    topKmh: _kmhFromTag(r.token),
    loco: _locoFromTag(r.token),
    isMe: isMe,
  );

  @override
  Future<Either<Failure, Unit>> submit({required int score, required int topKmh, required Locomotive loco}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    if (score <= 0) {
      return right(unit);
    }
    _keepPending(score, topKmh, loco);
    try {
      if (!await _signedIn()) {
        return left(const Failure(FailureType.notSignedIn));
      }
      await _sendPending().timeout(_timeout);
      return right(unit);
    } catch (e, st) {
      return left(_failureOf(e, st, 'submit'));
    }
  }

  /// Keeps the best unsent game; a lower one is not worth sending.
  void _keepPending(int score, int topKmh, Locomotive loco) {
    final int old = _prefs.getInt(_pendingScoreKey) ?? 0;
    if (score > old) {
      _prefs
        ..setInt(_pendingScoreKey, score)
        ..setInt(_pendingKmhKey, topKmh)
        ..setString(_pendingLocoKey, loco.name);
    }
  }

  Future<void> _sendPending() async {
    final int score = _prefs.getInt(_pendingScoreKey) ?? 0;
    if (score <= 0) {
      return;
    }
    final String? loco = _prefs.getString(_pendingLocoKey);
    // top speed, then the locomotive: "312.maglev" (Play Games allows letters, digits and . in a tag)
    final String tag = '${_prefs.getInt(_pendingKmhKey) ?? 0}${loco == null ? '' : '.$loco'}';
    // A failed send throws, so the score stays pending.
    await GamesServices.submitScore(
      score: Score(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        value: score,
        token: tag,
      ),
    );
    // a better game may have ended while this one was being sent: that one stays pending
    if (_prefs.getInt(_pendingScoreKey) != score) {
      return;
    }
    await _prefs.remove(_pendingScoreKey);
    await _prefs.remove(_pendingKmhKey);
    await _prefs.remove(_pendingLocoKey);
  }

  /// The tag is the top speed in km/h, then (since the garage) a dot and the locomotive: "312.maglev" or "312".
  int? _kmhFromTag(String? tag) {
    final int? v = int.tryParse((tag ?? '').split('.').first);
    return v == null || v <= 0 ? null : v;
  }

  Locomotive? _locoFromTag(String? tag) {
    final List<String> parts = (tag ?? '').split('.');
    return parts.length < 2 ? null : Locomotive.values.where((l) => l.name == parts[1]).firstOrNull;
  }
}
