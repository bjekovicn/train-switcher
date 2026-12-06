import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/daily/domain/daily_mission.dart';
import '/app/daily/domain/daily_repository.dart';
import '/app/daily/domain/daily_reward.dart';
import '/app/ride/domain/ride_event.dart';
import '/app/ride/domain/ride_summary.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: DailyRepository)
class DailyRepositoryImpl implements DailyRepository {
  DailyRepositoryImpl(this._prefs);

  static const String _lastClaim = 'daily.lastClaim';
  static const String _lastDay = 'daily.lastDay';
  static const String _bonus = 'daily.bonus';
  static const String _missionDay = 'daily.missionDay';
  static const String _missionPrefix = 'daily.mission.';
  static const String _stars = 'daily.stars';
  static const String _playedOn = 'daily.playedOn';
  static const String _livery = 'daily.livery7';
  final SharedPreferences _prefs;

  /// Today as days since the epoch, by the phone's local date.
  int get _today {
    final DateTime n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  @override
  int? get rewardDue =>
      DailyReward.due(today: _today, lastClaim: _prefs.getInt(_lastClaim), lastDay: _prefs.getInt(_lastDay) ?? 0);

  @override
  int get rewardDay => _prefs.getInt(_lastClaim) == _today ? _prefs.getInt(_lastDay) ?? 0 : 0;

  @override
  Future<Either<Failure, Unit>> claimReward({int times = 1}) async {
    final int? day = rewardDue;
    if (day == null) {
      return right(unit);
    }
    try {
      // an unused bonus from an earlier day stays; the same kind keeps the longer one
      final Map<GiftKind, int> by = {for (final RideBonus b in pendingBonus) b.kind: b.times};
      for (final GiftKind k in DailyReward.days[day - 1]) {
        by[k] = by[k] == null || by[k]! < times ? times : by[k]!;
      }
      await Future.wait([
        _prefs.setInt(_lastClaim, _today),
        _prefs.setInt(_lastDay, day),
        _prefs.setStringList(_bonus, [for (final MapEntry<GiftKind, int> e in by.entries) '${e.key.name}:${e.value}']),
        if (day == DailyReward.liveryDay) _prefs.setBool(_livery, true),
      ]);
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.storage));
    }
  }

  @override
  List<RideBonus> get pendingBonus => [
    for (final String s in _prefs.getStringList(_bonus) ?? const [])
      if (GiftKind.values.where((k) => k.name == s.split(':').first).firstOrNull case final GiftKind k)
        RideBonus(k, times: int.tryParse(s.split(':').last) ?? 1),
  ];

  @override
  Future<List<RideBonus>> takeBonus() async {
    final List<RideBonus> b = pendingBonus;
    await _prefs.remove(_bonus);
    return b;
  }

  // today's progress; a new day starts with new missions and nothing done
  double _value(DailyMission m) =>
      _prefs.getInt(_missionDay) == _today ? _prefs.getDouble('$_missionPrefix${m.name}') ?? 0 : 0;

  @override
  List<MissionProgress> get missions => [
    for (final DailyMission m in DailyMission.of(_today)) MissionProgress(m, _value(m)),
  ];

  @override
  Future<List<DailyMission>> recordGame(RideSummary game) async {
    final List<DailyMission> done = [];
    final List<MissionProgress> before = missions;
    await _prefs.setInt(_missionDay, _today);
    for (final MissionProgress p in before) {
      if (p.done) {
        await _prefs.setDouble('$_missionPrefix${p.mission.name}', p.value);
        continue;
      }
      final double v = p.mission.after(p.value, game);
      await _prefs.setDouble('$_missionPrefix${p.mission.name}', v);
      if (v >= p.mission.goal) {
        done.add(p.mission);
      }
    }
    // missions of other days are cleared, so an old value never counts again
    for (final DailyMission m in DailyMission.values) {
      if (!before.any((p) => p.mission == m)) {
        await _prefs.remove('$_missionPrefix${m.name}');
      }
    }
    await _prefs.setInt(_stars, stars + done.length);
    await _prefs.setInt(_playedOn, _today);
    return done;
  }

  @override
  int get stars => _prefs.getInt(_stars) ?? 0;

  @override
  bool get weekDone => _prefs.getBool(_livery) ?? false;

  @override
  bool get playedToday => _prefs.getInt(_playedOn) == _today;
}
