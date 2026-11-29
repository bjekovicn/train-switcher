import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/app/settings/domain/settings_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);

  /// The old single "sound" switch; it is the default for both new switches.
  static const String _soundKey = 'sound';
  static const String _musicKey = 'music';
  static const String _effectsKey = 'effects';
  static const String _languageKey = 'language';
  final SharedPreferences _prefs;

  @override
  bool get musicOn => _prefs.getBool(_musicKey) ?? _prefs.getBool(_soundKey) ?? true;

  @override
  bool get effectsOn => _prefs.getBool(_effectsKey) ?? _prefs.getBool(_soundKey) ?? true;

  @override
  String? get languageCode => _prefs.getString(_languageKey);

  @override
  Future<Either<Failure, Unit>> setMusicOn(bool on) => _save(() => _prefs.setBool(_musicKey, on));

  @override
  Future<Either<Failure, Unit>> setEffectsOn(bool on) => _save(() => _prefs.setBool(_effectsKey, on));

  @override
  Future<Either<Failure, Unit>> setLanguageCode(String? code) =>
      _save(() => code == null ? _prefs.remove(_languageKey) : _prefs.setString(_languageKey, code));

  Future<Either<Failure, Unit>> _save(Future<bool> Function() write) async {
    try {
      await write();
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e, fallback: FailureType.storage));
    }
  }
}
