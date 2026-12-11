/// Where a rewarded ad was offered; the name goes to Analytics as `place`.
enum AdPlace {
  continueRide('continue'),
  dailyDouble('daily_double'),
  streakSave('streak_save'),
  missionSwap('mission_swap'),
  shieldStart('shield_start'),
  endGift('end_gift'),
  junctionContinue('junction_continue'),
  junctionDouble('junction_double'),
  junctionSkip('junction_skip');

  const AdPlace(this.key);

  final String key;
}
