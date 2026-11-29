import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/settings/domain/settings_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  static const String _soundKey = 'sound';
  final SharedPreferences _prefs;

  @override
  bool get soundOn => _prefs.getBool(_soundKey) ?? true;

  @override
  Future<Either<Failure, Unit>> setSoundOn(bool on) async {
    try {
      await _prefs.setBool(_soundKey, on);
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.storage));
    }
  }
}
