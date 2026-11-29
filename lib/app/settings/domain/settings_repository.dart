import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';

abstract interface class SettingsRepository {
  bool get musicOn;

  bool get effectsOn;

  /// Language code chosen in the settings; null follows the phone's language.
  String? get languageCode;

  Future<Either<Failure, Unit>> setMusicOn(bool on);

  Future<Either<Failure, Unit>> setEffectsOn(bool on);

  Future<Either<Failure, Unit>> setLanguageCode(String? code);
}
