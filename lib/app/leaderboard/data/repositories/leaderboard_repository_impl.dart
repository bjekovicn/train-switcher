import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:games_services/games_services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/leaderboard/data/leaderboard_ids.dart';
import '/app/leaderboard/domain/leaderboard_entry.dart';
import '/app/leaderboard/domain/leaderboard_repository.dart';
import '/app/leaderboard/domain/leaderboard_top.dart';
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
      return left(FailureMapper.fromException(e, fallback: FailureType.network));
    }
  }

  @override
  Future<Either<Failure, LeaderboardTop>> top({int count = 20}) async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (!await GamesServices.isSignedIn) {
        return left(const Failure(FailureType.notSignedIn));
      }
      final List<LeaderboardScoreData>? rows = await GamesServices.loadLeaderboardScores(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        scope: PlayerScope.global,
        timeScope: TimeScope.allTime,
        forceRefresh: true,
        maxResults: count,
      );
      final List<LeaderboardEntry> entries = [
        for (final LeaderboardScoreData r in rows ?? const <LeaderboardScoreData>[])
          _entry(r, isMe: _playerId != null && r.scoreHolder.playerID == _playerId),
      ];
      final LeaderboardEntry? inList = entries.where((e) => e.isMe).firstOrNull;
      return right(LeaderboardTop(entries: entries, me: inList ?? await _me()));
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.network));
    }
  }

  /// The signed-in player's own all-time best and rank; null when they have no score yet (Play Games then
  /// answers with an error) or it cannot be loaded, so the top list still shows.
  Future<LeaderboardEntry?> _me() async {
    try {
      final LeaderboardScoreData? r = await Leaderboards.getPlayerScoreObject(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        scope: PlayerScope.global,
        timeScope: TimeScope.allTime,
      );
      return r == null || r.rawScore <= 0 ? null : _entry(r, isMe: true);
    } catch (_) {
      return null;
    }
  }

  LeaderboardEntry _entry(LeaderboardScoreData r, {required bool isMe}) => LeaderboardEntry(
    rank: r.rank,
    name: r.scoreHolder.displayName,
    score: r.rawScore,
    topKmh: _kmhFromTag(r.token),
    isMe: isMe,
  );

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
      return left(FailureMapper.fromException(e, fallback: FailureType.network));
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
    // A failed send throws, so the score stays pending.
    await GamesServices.submitScore(
      score: Score(
        iOSLeaderboardID: LeaderboardIds.iosAllTime,
        androidLeaderboardID: LeaderboardIds.android,
        value: score,
        token: tag,
      ),
    );
    await _prefs.remove(_pendingScoreKey);
    await _prefs.remove(_pendingKmhKey);
  }

  /// The tag is the top speed in km/h as a plain number.
  int? _kmhFromTag(String? tag) {
    final int? v = int.tryParse(tag ?? '');
    return v == null || v <= 0 ? null : v;
  }
}
