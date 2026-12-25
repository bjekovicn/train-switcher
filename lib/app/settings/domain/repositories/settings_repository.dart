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

  /// Vibration at moments that matter (a life lost, a gift, a record); on by default.
  bool get vibrationOn;

  Future<Either<Failure, Unit>> setVibrationOn(bool on);

  /// The guided first junctions were played (or skipped). False again after "Replay tutorial".
  bool get tutorialDone;

  Future<Either<Failure, Unit>> setTutorialDone(bool done);

  /// One-line tips the player has already seen (each shows once ever).
  bool tipSeen(String key);

  Future<Either<Failure, Unit>> markTipSeen(String key);
}
