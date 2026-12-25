import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: StatsRepository)
class StatsRepositoryImpl implements StatsRepository {
  StatsRepositoryImpl(this._prefs);

  static const String _prefix = 'stats.ride.';
  final SharedPreferences _prefs;

  int _i(String k) => _prefs.getInt('$_prefix$k') ?? 0;
  double _d(String k) => _prefs.getDouble('$_prefix$k') ?? 0;

  @override
  PlayerStatsEntity get stats => PlayerStatsEntity(
    games: _i('games'),
    stations: _i('stations'),
    passengers: _i('passengers'),
    gifts: _i('gifts'),
    giftKinds: {
      for (final GiftKind k in GiftKind.values)
        if (_i('gift.${k.name}') > 0) k: _i('gift.${k.name}'),
    },
    baitsAvoided: _i('baitsAvoided'),
    tunnels: _i('tunnels'),
    km: _d('km'),
    seconds: _d('seconds'),
    bestStreak: _i('bestStreak'),
    topKmh: _i('topKmh'),
    farthestJunction: _i('farthestJunction'),
  );

  @override
  Future<Either<Failure, Unit>> record(PlayerStatsEntity game) async {
    try {
      final PlayerStatsEntity s = stats.add(game);
      await Future.wait([
        _prefs.setInt('${_prefix}games', s.games),
        _prefs.setInt('${_prefix}stations', s.stations),
        _prefs.setInt('${_prefix}passengers', s.passengers),
        _prefs.setInt('${_prefix}gifts', s.gifts),
        for (final MapEntry<GiftKind, int> e in s.giftKinds.entries)
          _prefs.setInt('${_prefix}gift.${e.key.name}', e.value),
        _prefs.setInt('${_prefix}baitsAvoided', s.baitsAvoided),
        _prefs.setInt('${_prefix}tunnels', s.tunnels),
        _prefs.setDouble('${_prefix}km', s.km),
        _prefs.setDouble('${_prefix}seconds', s.seconds),
        _prefs.setInt('${_prefix}bestStreak', s.bestStreak),
        _prefs.setInt('${_prefix}topKmh', s.topKmh),
        _prefs.setInt('${_prefix}farthestJunction', s.farthestJunction),
      ]);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'stats.record', fallback: FailureType.storage));
    }
  }
}
