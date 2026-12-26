import '/core/diagnostics/diagnostics.dart';
import '/core/error_handling/failure.dart';

abstract final class FailureMapper {
  /// Maps a caught exception to a [Failure] and records it: every caught error leaves a breadcrumb, and an
  /// unexpected one (storage, audio, a bug) also goes to Crashlytics as a non-fatal with its stack and where it
  /// happened. Expected ones (no network, not signed in, a service that is down) are only breadcrumbs, so they never
  /// push real problems out of a session's report (Crashlytics keeps only a few non-fatals per session).
  static Failure fromException(
    Object e, {
    FailureType fallback = FailureType.unexpected,
    StackTrace? stack,
    String where = 'unknown',
  }) {
    final bool expected = switch (fallback) {
      FailureType.network || FailureType.notSignedIn || FailureType.serviceUnavailable => true,
      _ => false,
    };
    if (expected) {
      Diagnostics.log('caught', '$where (${fallback.name}): $e');
    } else {
      Diagnostics.report(e, stack, reason: 'caught: $where (${fallback.name})');
    }
    return Failure(fallback, e.toString());
  }
}
