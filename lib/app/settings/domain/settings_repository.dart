import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';

abstract interface class SettingsRepository {
  bool get soundOn;

  Future<Either<Failure, Unit>> setSoundOn(bool on);
}
