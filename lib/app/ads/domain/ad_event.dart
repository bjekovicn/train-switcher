/// What happened to an ad, for Analytics: the ads feature only says it, `LogAdEvents` writes it down.
sealed class AdEvent {
  const AdEvent();
}

/// The player picked a rewarded ad at [place] ([ready]: one was loaded).
class AdRewardTapped extends AdEvent {
  const AdRewardTapped({required this.place, required this.ready});

  final String place;
  final bool ready;
}

/// A rewarded ad closed ([earned]: watched to the reward).
class AdRewardClosed extends AdEvent {
  const AdRewardClosed({required this.place, required this.earned});

  final String place;
  final bool earned;
}

/// A chance for a full-screen ad: `shown`, `not_due`, `not_ready`, `spared` or `off`.
class AdInterstitialChecked extends AdEvent {
  const AdInterstitialChecked(this.result);

  final String result;
}

/// Revenue of one ad impression from AdMob.
class AdPaid extends AdEvent {
  const AdPaid({
    required this.format,
    required this.place,
    required this.valueMicros,
    required this.currency,
    required this.precision,
  });

  final String format;
  final String place;
  final int valueMicros;
  final String currency;
  final String precision;
}
