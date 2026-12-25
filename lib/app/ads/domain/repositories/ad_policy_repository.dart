import '/app/ads/domain/entities/ad_policy_entity.dart';

/// The ad timing in force for this launch. Values fetched now count from the next launch, so the rules never change
/// in the middle of a session.
abstract interface class AdPolicyRepository {
  AdPolicyEntity get policy;
}
