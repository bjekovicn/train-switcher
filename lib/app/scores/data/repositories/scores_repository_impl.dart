import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/scores/domain/entities/game_mode.dart';
import '/app/scores/domain/repositories/scores_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: ScoresRepository)
class ScoresRepositoryImpl implements ScoresRepository {
  ScoresRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  String _key(GameMode mode) => 'best.${mode.name}';

  @override
  int best(GameMode mode) => _prefs.getInt(_key(mode)) ?? 0;

  @override
  Future<Either<Failure, bool>> submit(GameMode mode, int score) async {
    try {
      if (score <= best(mode)) {
        return right(false);
      }
      await _prefs.setInt(_key(mode), score);
      return right(true);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'scores.submit', fallback: FailureType.storage));
    }
  }
}
