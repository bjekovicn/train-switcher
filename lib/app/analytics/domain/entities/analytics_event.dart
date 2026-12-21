/// One Analytics event: a name (at most 40 characters) and up to 25 parameters (text or numbers only).
///
/// Only what the ad model in `docs/DECISIONS.html` needs: no personal data, no location, no list of apps.
class AnalyticsEvent {
  const AnalyticsEvent(this.name, [this.params = const {}]);

  /// A ride starts ([rideN]: games finished on this phone before it, plus one).
  factory AnalyticsEvent.rideStart({
    required int rideN,
    required String loco,
    required bool shieldAd,
    required bool tutorial,
  }) => AnalyticsEvent('ride_start', {
    'ride_n': rideN,
    'loco': loco,
    'shield_ad': _flag(shieldAd),
    'tutorial': _flag(tutorial),
  });

  /// A ride ended (after a declined or failed "continue").
  factory AnalyticsEvent.rideEnd({
    required int rideN,
    required int score,
    required int topSpeed,
    required int junctions,
    required int seconds,
    required String end,
    required bool continued,
    required int stashUsed,
    required int comboMax,
    required bool newBest,
  }) => AnalyticsEvent('ride_end', {
    'ride_n': rideN,
    'score': score,
    'top_speed': topSpeed,
    'junctions': junctions,
    'duration_s': seconds,
    'end': end,
    'continued': _flag(continued),
    'stash_used': stashUsed,
    'combo_max': comboMax,
    'new_best': _flag(newBest),
  });

  /// Where the app was opened from: `reminder` (a tap on the daily reminder) or `icon` (anything else).
  /// A Junction level ended ([level] 0 = the daily level).
  factory AnalyticsEvent.junctionEnd({
    required int level,
    required bool won,
    required int stars,
    required int seconds,
    required bool continued,
    required String twist,
  }) => AnalyticsEvent('junction_end', {
    'level': level,
    'won': _flag(won),
    'stars': stars,
    'duration_s': seconds,
    'continued': _flag(continued),
    'twist': twist,
  });

  factory AnalyticsEvent.appOpenSource({required bool reminder}) =>
      AnalyticsEvent('app_open_source', {'source': reminder ? 'reminder' : 'icon'});

  factory AnalyticsEvent.tutorialComplete() => const AnalyticsEvent('tutorial_complete');

  /// Today's daily reward was taken ([day] 1–7 of the week).
  factory AnalyticsEvent.dailyClaim({required int day, required bool doubled}) =>
      AnalyticsEvent('daily_claim', {'day': day, 'doubled': _flag(doubled)});

  factory AnalyticsEvent.missionDone({required String mission, required String tier, required int stars}) =>
      AnalyticsEvent('mission_done', {'mission': mission, 'tier': tier, 'stars': stars});

  factory AnalyticsEvent.locoUnlock(String loco) => AnalyticsEvent('loco_unlock', {'loco': loco});

  /// A rewarded ad was offered on screen ([ready]: one is loaded).
  factory AnalyticsEvent.rewardOffer({required String place, required bool ready}) =>
      AnalyticsEvent('reward_offer', {'place': place, 'ready': _flag(ready)});

  /// The player picked a rewarded ad.
  factory AnalyticsEvent.rewardTap({required String place, required bool ready}) =>
      AnalyticsEvent('reward_tap', {'place': place, 'ready': _flag(ready)});

  /// A rewarded ad closed ([earned]: watched to the reward).
  factory AnalyticsEvent.rewardDone({required String place, required bool earned}) =>
      AnalyticsEvent('reward_done', {'place': place, 'earned': _flag(earned)});

  /// "Free power-up for your stash" on home was tapped ([left]: ads left today).
  factory AnalyticsEvent.stashPickOpen({required int left}) => AnalyticsEvent('stash_pick_open', {'left': left});

  /// A power-up was picked in it (shield, magnet, car, life); the ad follows (reward_tap / reward_done, stash_power).
  factory AnalyticsEvent.stashPick(String kind) => AnalyticsEvent('stash_pick', {'kind': kind});

  /// It was closed without a pick.
  factory AnalyticsEvent.stashPickSkip() => const AnalyticsEvent('stash_pick_skip');

  /// Leaving the end screen: what happened to the full-screen ad (shown, not_due, not_ready, off).
  factory AnalyticsEvent.interResult(String result) => AnalyticsEvent('inter_result', {'result': result});

  /// Revenue of one ad impression from AdMob. Not called ad_impression, so it is never counted twice with the event
  /// the AdMob link logs on its own.
  factory AnalyticsEvent.adPaid({
    required String format,
    required String place,
    required int valueMicros,
    required String currency,
    required String precision,
  }) => AnalyticsEvent('ad_paid', {
    'format': format,
    'place': place,
    'value_micros': valueMicros,
    'currency': currency,
    'precision': precision,
  });

  final String name;
  final Map<String, Object> params;

  static int _flag(bool v) => v ? 1 : 0;
}
