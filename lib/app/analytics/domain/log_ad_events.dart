import 'dart:async';

import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/ad_event.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/entities/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';

/// Logs every [AdEvent]: `reward_tap`, `reward_done`, `inter_result`, `ad_paid`.
@lazySingleton
class LogAdEvents {
  LogAdEvents(this._ads, this._analytics);

  final AdsRepository _ads;
  final AnalyticsRepository _analytics;
  StreamSubscription<AdEvent>? _subscription;

  /// Starts listening (before the ads start); a second call does nothing.
  void start() => _subscription ??= _ads.events.listen((event) => _analytics.log(_analyticsEvent(event)));

  static AnalyticsEvent _analyticsEvent(AdEvent event) => switch (event) {
    AdRewardTapped() => AnalyticsEvent.rewardTap(place: event.place, ready: event.ready),
    AdRewardClosed() => AnalyticsEvent.rewardDone(place: event.place, earned: event.earned),
    AdInterstitialChecked() => AnalyticsEvent.interResult(event.result),
    AdPaid() => AnalyticsEvent.adPaid(
      format: event.format,
      place: event.place,
      valueMicros: event.valueMicros,
      currency: event.currency,
      precision: event.precision,
    ),
  };
}
