import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/daily/domain/entities/daily_mission.dart';
import '/app/daily/domain/entities/mission_pick_entity.dart';
import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/daily/domain/entities/missions_result_entity.dart';
import '/app/daily/domain/logic/daily_reward.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_summary.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: DailyRepository)
class DailyRepositoryImpl implements DailyRepository {
  DailyRepositoryImpl(this._prefs) {
    _migrateBonus();
  }

  static const String _lastClaim = 'daily.lastClaim';
  static const String _lastDay = 'daily.lastDay';
  static const String _savedOn = 'daily.savedOn';
  static const String _bonus = 'daily.bonus';
  static const String _stashPrefix = 'daily.stash.';
  static const String _missionDay = 'daily.missionDay';
  static const String _missionPrefix = 'daily.mission.';
  static const String _picksDay = 'daily.picksDay';
  static const String _picks = 'daily.picks';
  static const String _allDoneOn = 'daily.allDoneOn';
  static const String _stars = 'daily.stars';
  static const String _playedOn = 'daily.playedOn';
  static const String _livery = 'daily.livery7';

  /// The kinds the stash holds; a life only comes from the rewarded "power-up for your stash" on home.
  static const List<GiftKind> stashKinds = [GiftKind.shield, GiftKind.magnet, GiftKind.car, GiftKind.life];

  /// The kinds a random stash gift (end screen, all missions) can be.
  static const List<GiftKind> randomKinds = [GiftKind.shield, GiftKind.magnet, GiftKind.car];
  final SharedPreferences _prefs;
  final math.Random _rnd = math.Random();

  /// Today as days since the epoch, by the phone's local date.
  int get _today {
    final DateTime n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  // A bonus saved for the next game before 1.1 goes into the stash (a rocket or slow motion becomes a shield).
  void _migrateBonus() {
    final List<String>? old = _prefs.getStringList(_bonus);
    if (old == null) {
      return;
    }
    final Map<GiftKind, int> s = stash;
    for (final String b in old) {
      final GiftKind k = GiftKind.values.where((g) => g.name == b.split(':').first).firstOrNull ?? GiftKind.shield;
      final GiftKind into = stashKinds.contains(k) ? k : GiftKind.shield;
      s[into] = (s[into] ?? 0) + (int.tryParse(b.split(':').last) ?? 1);
    }
    for (final MapEntry<GiftKind, int> e in s.entries) {
      _prefs.setInt('$_stashPrefix${e.key.name}', e.value);
    }
    _prefs.remove(_bonus);
  }

  @override
  int? get rewardDue =>
      DailyReward.due(today: _today, lastClaim: _prefs.getInt(_lastClaim), lastDay: _prefs.getInt(_lastDay) ?? 0);

  @override
  int get rewardDay => _prefs.getInt(_lastClaim) == _today ? _prefs.getInt(_lastDay) ?? 0 : 0;

  @override
  int get streak {
    final int? last = _prefs.getInt(_lastClaim);
    return last == _today || last == _today - 1 ? _prefs.getInt(_lastDay) ?? 0 : 0;
  }

  @override
  int? get streakSaveDay => DailyReward.saveable(
    today: _today,
    lastClaim: _prefs.getInt(_lastClaim),
    lastDay: _prefs.getInt(_lastDay) ?? 0,
    savedOn: _prefs.getInt(_savedOn),
  );

  @override
  Future<Either<Failure, Unit>> saveStreak() async {
    if (streakSaveDay == null) {
      return right(unit);
    }
    try {
      await Future.wait([_prefs.setInt(_lastClaim, _today - 1), _prefs.setInt(_savedOn, _today)]);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'daily.saveStreak', fallback: FailureType.storage));
    }
  }

  @override
  Future<Either<Failure, Unit>> claimReward({int times = 1}) async {
    final int? day = rewardDue;
    if (day == null) {
      return right(unit);
    }
    try {
      final Map<GiftKind, int> s = stash;
      for (final GiftKind k in DailyReward.days[day - 1]) {
        s[k] = (s[k] ?? 0) + times;
      }
      await Future.wait([
        _prefs.setInt(_lastClaim, _today),
        _prefs.setInt(_lastDay, day),
        for (final MapEntry<GiftKind, int> e in s.entries) _prefs.setInt('$_stashPrefix${e.key.name}', e.value),
        if (day == DailyReward.chestDay) ...[
          _prefs.setBool(_livery, true),
          _prefs.setInt(_stars, stars + DailyReward.chestStars),
        ],
      ]);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'daily.claimReward', fallback: FailureType.storage));
    }
  }

  @override
  Map<GiftKind, int> get stash => {
    for (final GiftKind k in stashKinds) k: _prefs.getInt('$_stashPrefix${k.name}') ?? 0,
  };

  @override
  Future<bool> useStash(GiftKind kind) async {
    final int n = stash[kind] ?? 0;
    if (n <= 0) {
      return false;
    }
    await _prefs.setInt('$_stashPrefix${kind.name}', n - 1);
    return true;
  }

  @override
  Future<GiftKind> giftToStash() async {
    final GiftKind kind = randomKinds[_rnd.nextInt(randomKinds.length)];
    await _addStash(kind);
    return kind;
  }

  @override
  Future<void> addToStash(List<GiftKind> kinds) async {
    for (final GiftKind k in kinds) {
      await _addStash(k);
    }
  }

  Future<void> _addStash(GiftKind kind) =>
      _prefs.setInt('$_stashPrefix${kind.name}', (_prefs.getInt('$_stashPrefix${kind.name}') ?? 0) + 1);

  // Today's picks: by the date, or the ones saved after a swap.
  List<MissionPickEntity> get _picksToday {
    if (_prefs.getInt(_picksDay) == _today) {
      final List<MissionPickEntity> saved = [
        for (final String s in _prefs.getStringList(_picks) ?? const [])
          if (DailyMission.values.where((m) => m.name == s.split(':').first).firstOrNull case final DailyMission m)
            MissionPickEntity(m, int.tryParse(s.split(':').last)?.clamp(0, 2) ?? 0),
      ];
      if (saved.length == 3) {
        return saved;
      }
    }
    return MissionPickEntity.ofDay(_today);
  }

  // today's progress; a new day starts with new missions and nothing done
  double _value(DailyMission m) =>
      _prefs.getInt(_missionDay) == _today ? _prefs.getDouble('$_missionPrefix${m.name}') ?? 0 : 0;

  @override
  List<MissionProgressEntity> get missions => [
    for (final MissionPickEntity p in _picksToday) MissionProgressEntity(p, _value(p.mission)),
  ];

  @override
  List<MissionProgressEntity> preview(RideSummary game) => [
    for (final MissionProgressEntity p in missions)
      p.done ? p : MissionProgressEntity(p.pick, p.mission.after(p.value, game, live: true)),
  ];

  @override
  Future<MissionsResultEntity> recordGame(RideSummary game) async {
    final List<MissionProgressEntity> before = missions;
    final List<MissionProgressEntity> after = [
      for (final MissionProgressEntity p in before)
        p.done ? p : MissionProgressEntity(p.pick, p.mission.after(p.value, game)),
    ];
    final List<MissionProgressEntity> done = [
      for (int i = 0; i < after.length; i++)
        if (after[i].done && !before[i].done) after[i],
    ];
    await _prefs.setInt(_missionDay, _today);
    for (final MissionProgressEntity p in after) {
      await _prefs.setDouble('$_missionPrefix${p.mission.name}', p.value);
    }
    // missions of other days are cleared, so an old value never counts again
    for (final DailyMission m in DailyMission.values) {
      if (!after.any((p) => p.mission == m)) {
        await _prefs.remove('$_missionPrefix${m.name}');
      }
    }
    await _prefs.setInt(_stars, stars + done.fold(0, (s, p) => s + p.stars));
    await _prefs.setInt(_playedOn, _today);
    GiftKind? bonus;
    if (after.every((p) => p.done) && _prefs.getInt(_allDoneOn) != _today) {
      bonus = randomKinds[_rnd.nextInt(randomKinds.length)];
      await _addStash(bonus);
      await _prefs.setInt(_allDoneOn, _today);
    }
    return MissionsResultEntity(done: done, bonus: bonus);
  }

  @override
  bool get canSwap => _prefs.getInt(_picksDay) != _today;

  @override
  Future<Either<Failure, Unit>> swapMission(int index) async {
    final List<MissionProgressEntity> now = missions;
    if (!canSwap || index < 0 || index >= now.length || now[index].done) {
      return right(unit);
    }
    try {
      final List<DailyMission> free = [
        for (final DailyMission m in DailyMission.values)
          if (!now.any((p) => p.mission == m)) m,
      ];
      final MissionPickEntity old = now[index].pick;
      final List<MissionPickEntity> picks = [for (final MissionProgressEntity p in now) p.pick]
        ..[index] = MissionPickEntity(free[_rnd.nextInt(free.length)], old.tier);
      await Future.wait([
        _prefs.setInt(_picksDay, _today),
        _prefs.setStringList(_picks, [for (final MissionPickEntity p in picks) '${p.mission.name}:${p.tier}']),
        _prefs.remove('$_missionPrefix${old.mission.name}'),
      ]);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'daily.swapMission', fallback: FailureType.storage));
    }
  }

  @override
  bool get allDone => missions.every((p) => p.done);

  @override
  int get stars => _prefs.getInt(_stars) ?? 0;

  @override
  bool get weekDone => _prefs.getBool(_livery) ?? false;

  @override
  bool get playedToday => _prefs.getInt(_playedOn) == _today;
}
