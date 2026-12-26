import 'package:injectable/injectable.dart';

import '/app/ads/data/services/ad_policy_remote_config_service.dart';
import '/app/ads/domain/entities/ad_policy_entity.dart';
import '/app/ads/domain/repositories/ad_policy_repository.dart';

@LazySingleton(as: AdPolicyRepository)
class AdPolicyRepositoryImpl implements AdPolicyRepository {
  AdPolicyRepositoryImpl(this._service);

  final AdPolicyRemoteConfigService _service;

  @override
  AdPolicyEntity get policy => _service.policy;
}
