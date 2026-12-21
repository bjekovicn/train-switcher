import 'package:injectable/injectable.dart';

import '/app/ads/data/sources/ad_policy_remote_config_source.dart';
import '/app/ads/domain/entities/ad_policy_entity.dart';
import '/app/ads/domain/repositories/ad_policy_repository.dart';

@LazySingleton(as: AdPolicyRepository)
class AdPolicyRepositoryImpl implements AdPolicyRepository {
  AdPolicyRepositoryImpl(this._source);

  final AdPolicyRemoteConfigSource _source;

  @override
  AdPolicyEntity get policy => _source.policy;
}
