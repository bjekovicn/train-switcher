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

  /// Test mode for testers (temporary, Nick 9.12.): no life is ever lost and the speedometer goes up to the top
  /// speed; a test game is never recorded (no best score, statistics, missions, achievements or leaderboard).
  bool get testMode;

  Future<Either<Failure, Unit>> setTestMode(bool on);

  /// One-line tips the player has already seen (each shows once ever).
  bool tipSeen(String key);

  Future<Either<Failure, Unit>> markTipSeen(String key);
}
