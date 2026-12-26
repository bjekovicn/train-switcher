enum FailureType { storage, audio, network, notSignedIn, notConfigured, serviceUnavailable, unexpected }

/// A failed operation. Pure Dart: carries a type and details for logs, never user-facing text.
class Failure {
  const Failure(this.type, [this.details]);

  final FailureType type;
  final String? details;

  @override
  String toString() => 'Failure($type, $details)';
}
