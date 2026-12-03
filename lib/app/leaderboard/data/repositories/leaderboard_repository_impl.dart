import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:games_services/games_services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/leaderboard/data/leaderboard_ids.dart';
import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_period.dart';
import '/app/leaderboard/domain/leaderboard_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: LeaderboardRepository)
class LeaderboardRepositoryImpl implements LeaderboardRepository {
  LeaderboardRepositoryImpl(this._prefs);

  static const String _pendingScoreKey = 'leaderboard.pendingScore';
  static const String _pendingKmhKey = 'leaderboard.pendingKmh';
  final SharedPreferences _prefs;
  String? _playerId;

  bool get _isIos => !kIsWeb && (Platform.isIOS || Platform.isMacOS);

  /// Only a real connection problem is reported as "no internet". Any other error (the games service
  /// refusing the app, for example a signing key that is not registered) is "service unavailable", and
  /// its details are logged, so a wrong setup never looks like a missing connection.
  Failure _failureOf(Object e) {
    debugPrint('Leaderboard error: $e');
    final String text = e.toString().toLowerCase();
    final bool offline =
        e is SocketException ||
        e is TimeoutException ||
        text.contains('network') ||
        text.contains('internet') ||
        text.contains('unable to resolve host') ||
        text.contains('timed out');
    return FailureMapper.fromException(e, fallback: offline ? FailureType.network : FailureType.serviceUnavailable);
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
  Future<Either<Failure, Unit>> signIn() async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (!await GamesServices.isSignedIn) {
        await GamesServices.signIn();
      }
      if (!await GamesServices.isSignedIn) {
        return left(const Failure(FailureType.notSignedIn));
      }
      _playerId = await GamesServices.getPlayerID();
      await _sendPending();
      return right(unit);
    } catch (e) {
      return left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, List<LeaderboardEntry>>> top(LeaderboardPeriod period, {int count = 25}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (!await GamesServices.isSignedIn) {
        return left(const Failure(FailureType.notSignedIn));
      }
      final bool week = period == LeaderboardPeriod.week;
      final List<LeaderboardScoreData>? rows = await GamesServices.loadLeaderboardScores(
        iOSLeaderboardID: week && LeaderboardIds.iosWeekly.isNotEmpty
            ? LeaderboardIds.iosWeekly
            : LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        scope: PlayerScope.global,
        timeScope: week ? TimeScope.week : TimeScope.allTime,
        forceRefresh: true,
        maxResults: count,
      );
      return right([
        for (final LeaderboardScoreData r in rows ?? const <LeaderboardScoreData>[])
          LeaderboardEntry(
            rank: r.rank,
            name: r.scoreHolder.displayName,
            score: r.rawScore,
            topKmh: _kmhFromTag(r.token),
            isMe: _playerId != null && r.scoreHolder.playerID == _playerId,
          ),
      ]);
    } catch (e) {
      return left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> submit({required int score, required int topKmh}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    if (score <= 0) {
      return right(unit);
    }
    _keepPending(score, topKmh);
    try {
      if (!await GamesServices.isSignedIn) {
        return left(const Failure(FailureType.notSignedIn));
      }
      await _sendPending();
      return right(unit);
    } catch (e) {
      return left(_failureOf(e));
    }
  }

  /// Keeps the best unsent game; a lower one is not worth sending.
  void _keepPending(int score, int topKmh) {
    final int old = _prefs.getInt(_pendingScoreKey) ?? 0;
    if (score > old) {
      _prefs
        ..setInt(_pendingScoreKey, score)
        ..setInt(_pendingKmhKey, topKmh);
    }
  }

  Future<void> _sendPending() async {
    final int score = _prefs.getInt(_pendingScoreKey) ?? 0;
    if (score <= 0) {
      return;
    }
    final String tag = '${_prefs.getInt(_pendingKmhKey) ?? 0}';
    // Game Center has two leaderboards (all time and weekly); Play Games keeps both views of one.
    // A failed send throws, so the score stays pending.
    await GamesServices.submitScore(
      score: Score(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        value: score,
        token: tag,
      ),
    );
    if (_isIos && LeaderboardIds.iosWeekly.isNotEmpty) {
      await GamesServices.submitScore(
        score: Score(iOSLeaderboardID: LeaderboardIds.iosWeekly, value: score, token: tag),
      );
    }
    await _prefs.remove(_pendingScoreKey);
    await _prefs.remove(_pendingKmhKey);
  }

  /// The tag is the top speed in km/h as a plain number.
  int? _kmhFromTag(String? tag) {
    final int? v = int.tryParse(tag ?? '');
    return v == null || v <= 0 ? null : v;
  }
}
