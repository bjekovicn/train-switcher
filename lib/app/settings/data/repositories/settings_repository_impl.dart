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
  static const String _vibrationKey = 'vibration';
  static const String _tutorialKey = 'tutorialDone';
  static const String _tipsKey = 'tipsSeen';
  static const String _testKey = 'testMode';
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

  @override
  bool get vibrationOn => _prefs.getBool(_vibrationKey) ?? true;

  @override
  Future<Either<Failure, Unit>> setVibrationOn(bool on) => _save(() => _prefs.setBool(_vibrationKey, on));

  @override
  bool get tutorialDone => _prefs.getBool(_tutorialKey) ?? false;

  @override
  Future<Either<Failure, Unit>> setTutorialDone(bool done) => _save(() => _prefs.setBool(_tutorialKey, done));

  @override
  bool get testMode => _prefs.getBool(_testKey) ?? false;

  @override
  Future<Either<Failure, Unit>> setTestMode(bool on) => _save(() => _prefs.setBool(_testKey, on));

  @override
  bool tipSeen(String key) => (_prefs.getStringList(_tipsKey) ?? const []).contains(key);

  @override
  Future<Either<Failure, Unit>> markTipSeen(String key) =>
      _save(() => _prefs.setStringList(_tipsKey, {...?_prefs.getStringList(_tipsKey), key}.toList()));

  Future<Either<Failure, Unit>> _save(Future<bool> Function() write) async {
    try {
      await write();
      return right(unit);
    } catch (e, st) {
      return left(FailureMapper.fromException(e, stack: st, where: 'settings._save', fallback: FailureType.storage));
    }
  }
}
