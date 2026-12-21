import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:games_services/games_services.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/achievements/data/achievement_ids.dart';
import '/app/achievements/domain/entities/ride_achievement.dart';
import '/app/achievements/domain/repositories/achievements_repository.dart';
import '/app/ride/domain/entities/ride_summary.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: AchievementsRepository)
class AchievementsRepositoryImpl implements AchievementsRepository {
  AchievementsRepositoryImpl(this._prefs);

  static const String _prefix = 'achievements.';
  final SharedPreferences _prefs;

  bool get _android => !kIsWeb && Platform.isAndroid;

  String _id(RideAchievement a) => _android ? AchievementIds.android[a] ?? '' : '';

  @override
  bool get isConfigured => _android && AchievementIds.android.values.any((id) => id.isNotEmpty);

  @override
  Future<List<RideAchievement>> report(RideSummary game, PlayerStatsEntity totals) async {
    final List<RideAchievement> unlocked = [];
    for (final RideAchievement a in RideAchievement.values) {
      final int before = _prefs.getInt('$_prefix${a.name}') ?? 0;
      final int now = math.max(before, a.progress(game, totals).clamp(0, a.goal));
      final bool unlock = before < a.goal && now >= a.goal;
      if (now > before) {
        await _prefs.setInt('$_prefix${a.name}', now);
      }
      if (unlock) {
        unlocked.add(a);
      }
      // what Play Games has not got yet (a failed send, for example offline, is sent after the next game)
      final String id = _id(a);
      // kept per ID: after new IDs from Play Console (achievements imported again) everything is sent again
      final int sent = _prefs.getInt('$_prefix${a.name}.sent.$id') ?? 0;
      final bool due = a.incremental ? now > sent : now >= a.goal && sent < a.goal;
      if (id.isEmpty || !due) {
        continue;
      }
      try {
        if (a.incremental) {
          await GamesServices.setSteps(
            achievement: Achievement(androidID: id, steps: a.stepsFor(now)),
          );
        } else {
          await GamesServices.unlock(achievement: Achievement(androidID: id));
        }
        await _prefs.setInt('$_prefix${a.name}.sent.$id', now);
      } catch (e) {
        Diagnostics.log('achievements', '${a.name} not sent: $e');
      }
    }
    return unlocked;
  }

  @override
  Future<Either<Failure, Unit>> show() async {
    if (!isConfigured) {
      return left(const Failure(FailureType.notConfigured));
    }
    try {
      if (!await GamesServices.isSignedIn) {
        await GamesServices.signIn();
      }
      await GamesServices.showAchievements();
      return right(unit);
    } catch (e, st) {
      return left(
        FailureMapper.fromException(e, stack: st, where: 'achievements.show', fallback: FailureType.serviceUnavailable),
      );
    }
  }
}
