import '/core/error_handling/failure.dart';
import '/core/gen/l10n/app_localizations.dart';

extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (type) {
    FailureType.storage => l10n.errorStorage,
    FailureType.audio => l10n.errorAudio,
    FailureType.network => l10n.errorNetwork,
    FailureType.notSignedIn => l10n.errorNotSignedIn,
    FailureType.notConfigured => l10n.errorNotConfigured,
    FailureType.serviceUnavailable => l10n.errorServiceUnavailable,
    FailureType.unexpected => l10n.errorUnexpected,
  };
}
