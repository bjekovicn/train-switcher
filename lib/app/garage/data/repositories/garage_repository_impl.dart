import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: GarageRepository)
class GarageRepositoryImpl implements GarageRepository {
  GarageRepositoryImpl(this._prefs);

  static const String _selected = 'garage.selected';
  static const String _owned = 'garage.owned';
  static const String _unseen = 'garage.unseen';
  final SharedPreferences _prefs;

  Set<Locomotive> _read(String key) {
    final List<String> names = _prefs.getStringList(key) ?? const [];
    return {
      for (final Locomotive l in Locomotive.values)
        if (names.contains(l.name)) l,
    };
  }

  Future<void> _write(String key, Set<Locomotive> set) => _prefs.setStringList(key, [for (final l in set) l.name]);

  @override
  Set<Locomotive> get owned {
    final Set<Locomotive> unlocked = _read(_owned);
    return {
      for (final Locomotive l in Locomotive.values)
        if (l.isFree || unlocked.contains(l)) l,
    };
  }

  @override
  Set<Locomotive> get unseen => _read(_unseen);

  @override
  Locomotive get selected {
    final String? name = _prefs.getString(_selected);
    final Locomotive l = Locomotive.values.firstWhere((x) => x.name == name, orElse: () => Locomotive.classic);
    return owned.contains(l) ? l : Locomotive.classic;
  }

  @override
  Future<Either<Failure, Unit>> select(Locomotive loco) async {
    if (!owned.contains(loco)) {
      return right(unit);
    }
    try {
      await _prefs.setString(_selected, loco.name);
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'garage.select', fallback: FailureType.storage));
    }
  }

  @override
  Future<List<Locomotive>> unlock(GarageProgress progress) async {
    final Set<Locomotive> have = owned;
    final List<Locomotive> fresh = progress.reached(have);
    if (fresh.isEmpty) {
      return fresh;
    }
    try {
      await Future.wait([
        _write(_owned, {...have, ...fresh}),
        _write(_unseen, {...unseen, ...fresh}),
      ]);
    } catch (e, st) {
      // Not saved: the same milestone unlocks it again after the next game.
      Diagnostics.report(e, st, reason: 'caught: garage.unlock (storage)');
    }
    return fresh;
  }

  @override
  Future<void> markSeen(Locomotive loco) async {
    final Set<Locomotive> u = unseen;
    if (u.remove(loco)) {
      try {
        await _write(_unseen, u);
      } catch (e, st) {
        // Only the dot stays.
        Diagnostics.report(e, st, reason: 'caught: garage.seen (storage)');
      }
    }
  }
}
