import '/app/ads/domain/ad_policy.dart';

/// The ad timing in force for this launch. Values fetched now count from the next launch, so the rules never change
/// in the middle of a session.
abstract interface class AdPolicyRepository {
  AdPolicy get policy;

  /// Takes the values fetched last time and fetches new ones in the background. Never fails: without Firebase or the
  /// internet the defaults stay.
  Future<void> initialize();
}
