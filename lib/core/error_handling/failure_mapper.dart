import '/core/error_handling/failure.dart';

abstract final class FailureMapper {
  static Failure fromException(Object e, {FailureType fallback = FailureType.unexpected}) =>
      Failure(fallback, e.toString());
}
