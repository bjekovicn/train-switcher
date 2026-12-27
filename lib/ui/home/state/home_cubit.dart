import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/achievements/domain/repositories/achievements_repository.dart';
import '/app/ads/domain/entities/ad_place.dart';
import '/app/ads/domain/repositories/ad_policy_repository.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/app/leaderboard/domain/entities/leaderboard_top_entity.dart';
import '/app/leaderboard/domain/repositories/leaderboard_repository.dart';
import '/app/reminder/domain/entities/reminder_text_entity.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/scores/domain/entities/game_mode.dart';
import '/app/scores/domain/repositories/scores_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/core/error_handling/failure.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/state/home_tab.dart';

/// Home screen: the best score on this device, the all-time leaderboard (top 20 and the player's own place), the daily
/// reward and today's missions. It also plans the reminders for a player who stays away ([reminderText] in the
/// player's language).
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._scores,
    this._leaderboard,
    this._daily,
    this._reminder,
    this._achievements,
    this._settings,
    this._stats,
    this._ads,
    this._garage,
    this._junction,
    this._analytics,
    this._policy,
    @factoryParam this._reminderText,
  ) : super(const HomeState()) {
    _adsChanged = _ads.changes.listen((_) => isClosed ? null : _loadAds());
    emit(state.copyWith(best: _scores.best(GameMode.ride), junctionDaily: _dailyOpen));
    // a moment later, so the screen already listens when the daily reward comes up
    Future<void>.delayed(Duration.zero, () => isClosed ? null : _loadDaily());
    signIn();
  }

  final ScoresRepository _scores;
  final LeaderboardRepository _leaderboard;
  final DailyRepository _daily;
  final ReminderRepository _reminder;
  final AchievementsRepository _achievements;
  final SettingsRepository _settings;
  final StatsRepository _stats;
  final AdsRepository _ads;
  final GarageRepository _garage;
  final JunctionRepository _junction;
  final AnalyticsRepository _analytics;
  final AdPolicyRepository _policy;
  final ReminderTextEntity? _reminderText;
  late final StreamSubscription<void> _adsChanged;

  /// The navigation bar: home or the leaderboard. Opening the leaderboard shows the last list at once and checks for a
  /// fresh one in the background (Nick, 27.12.); the screen changes only when the list did.
  void showTab(HomeTab tab) {
    emit(state.copyWith(tab: tab));
    final bool stale = switch (state.status) {
      LeaderboardStatus.ready || LeaderboardStatus.offline || LeaderboardStatus.unavailable => true,
      _ => false,
    };
    if (tab == HomeTab.leaderboard && stale && _checks == 0) {
      reloadLeaderboard();
    }
  }

  /// Leaderboard checks running now. Opening the tab starts no second one: while Google's automatic sign-in at the
  /// start still runs, it would find the player signed out.
  int _checks = 0;

  Future<void> _check(Future<void> Function() run) async {
    _checks++;
    try {
      await run();
    } finally {
      _checks--;
    }
  }

  // the reward waits until the tutorial game is behind, so the first game stays a plain one
  void _loadDaily() {
    emit(
      state.copyWith(
        rewardDue: () => _settings.tutorialDone ? _daily.rewardDue : null,
        rewardDay: _daily.rewardDay,
        streak: _daily.streak,
        streakSave: () => _settings.tutorialDone ? _daily.streakSaveDay : null,
        stash: _daily.stash,
        missions: _daily.missions,
        stars: _daily.stars,
        canSwap: _daily.canSwap,
        allDone: _daily.allDone,
      ),
    );
    _analytics
      ..setStreak(_daily.streak)
      ..setRides(_stats.stats.games);
    _loadAds();
    _loadGarage();
    final ReminderTextEntity? text = _reminderText;
    if (text != null) {
      // the notification permission is asked once, after the player's first game
      _reminder.plan(text, afterDays: _policy.policy.reminderDays, askPermission: _stats.stats.games > 0);
    }
  }

  // Milestones reached before the garage came (or a day-7 reward just taken) unlock here too.
  Future<void> _loadGarage() async {
    final List<Locomotive> fresh = await _garage.unlock(
      GarageProgress.of(_stats.stats, stars: _daily.stars, week: _daily.weekDone, junction: _junction.chaptersCleared),
    );
    for (final Locomotive l in fresh) {
      _analytics.log(AnalyticsEvent.locoUnlock(l.name));
    }
    if (!isClosed) {
      emit(state.copyWith(loco: _garage.selected, garageDot: _garage.unseen.isNotEmpty));
    }
  }

  bool get _dailyOpen => _junction.dailyStars(_junction.today) == null;

  /// Back from Junction: a locomotive may have been unlocked, the daily level may be done.
  void junctionClosed() =>
      emit(state.copyWith(loco: _garage.selected, garageDot: _garage.unseen.isNotEmpty, junctionDaily: _dailyOpen));

  /// Back from the garage: the locomotive that drives now.
  void garageClosed() => emit(state.copyWith(loco: _garage.selected, garageDot: _garage.unseen.isNotEmpty));

  void _loadAds() {
    final bool offer = _ads.enabled && _settings.tutorialDone;
    emit(
      state.copyWith(
        adsOn: _ads.enabled,
        stashAds: offer ? _ads.stashAdsLeftToday : 0,
        banner: () => _settings.tutorialDone ? _ads.bannerUnit : null,
      ),
    );
  }

  /// Revenue of one impression of the banner on home.
  void bannerPaid(int valueMicros, String currency, String precision) =>
      _ads.bannerPaid(place: 'home', valueMicros: valueMicros, currency: currency, precision: precision);

  /// A rewarded ad is loaded (else the screen says to try again in a moment).
  bool get adReady => _ads.rewardedReady;

  /// "Save my streak" after one missed day: a rewarded ad, then today's reward is the next day of the streak.
  /// False when no ad played to the end.
  Future<bool> saveStreak() async {
    if (!await _ads.showRewarded(AdPlace.streakSave)) {
      return false;
    }
    await _daily.saveStreak();
    _loadDaily();
    return true;
  }

  /// "Swap" on a mission: a rewarded ad, then another mission of the same difficulty. False when no ad played.
  Future<bool> swapMission(int index) async {
    if (!_daily.canSwap || !await _ads.showRewarded(AdPlace.missionSwap)) {
      return false;
    }
    await _daily.swapMission(index);
    _loadDaily();
    return true;
  }

  /// "Double the items": a rewarded ad, then today's reward twice. False when no ad played to the end.
  Future<bool> doubleReward() async {
    if (!await _ads.showRewarded(AdPlace.dailyDouble)) {
      return false;
    }
    await _daily.claimReward(times: 2);
    _analytics.log(AnalyticsEvent.dailyClaim(day: _daily.rewardDay, doubled: true));
    _loadDaily();
    return true;
  }

  /// The power-ups the player can pick for "Free power-up for your stash".
  static const List<GiftKind> stashPicks = [GiftKind.shield, GiftKind.magnet, GiftKind.car, GiftKind.life];

  /// "Free power-up for your stash" was tapped: the picker opens (Analytics, to see how many tap it at all).
  void stashPickOpened() => _analytics.log(AnalyticsEvent.stashPickOpen(left: state.stashAds));

  /// The picker closed without a pick.
  void stashPickClosed() => _analytics.log(AnalyticsEvent.stashPickSkip());

  /// The player picked [kind]: a rewarded ad, then one [kind] in the stash, used during a ride like the others.
  /// False when no ad played to the end.
  Future<bool> watchForStash(GiftKind kind) async {
    _analytics.log(AnalyticsEvent.stashPick(kind.name));
    if (_ads.stashAdsLeftToday <= 0 || !await _ads.showRewarded(AdPlace.stashPower)) {
      return false;
    }
    await _ads.stashAdUsed();
    await _daily.addToStash([kind]);
    _loadDaily();
    return true;
  }

  @override
  Future<void> close() async {
    await _adsChanged.cancel();
    return super.close();
  }

  /// Takes today's reward into the stash.
  Future<void> claimReward() async {
    await _daily.claimReward();
    _analytics.log(AnalyticsEvent.dailyClaim(day: _daily.rewardDay, doubled: false));
    _loadDaily();
  }

  /// Google's achievements screen; false when the achievements are not set up yet.
  Future<bool> showAchievements() async => (await _achievements.show()).isRight();

  /// Signs in (automatic at start, or from the button) and loads the leaderboard. With [prompt] false (after
  /// a game) Google's sign-in is not shown again: the list loads only when the player is already signed in.
  /// The cached list shows at once; the fresh one replaces it only when something changed.
  Future<void> signIn({bool prompt = true}) => _check(() => _signIn(prompt));

  Future<void> _signIn(bool prompt) async {
    if (!_leaderboard.isConfigured) {
      emit(state.copyWith(status: LeaderboardStatus.notConfigured));
      return;
    }
    _showCached();
    final Either<Failure, Unit> r = await _leaderboard.signIn(prompt: prompt);
    if (isClosed) {
      return;
    }
    await r.match((f) async => _fail(f), (_) => _load());
  }

  /// After a game: the new best and fresh lists.
  Future<void> refresh() async {
    emit(state.copyWith(best: _scores.best(GameMode.ride), junctionDaily: _dailyOpen));
    _loadDaily();
    if (state.status == LeaderboardStatus.ready) {
      await _load();
    } else if (state.status != LeaderboardStatus.notConfigured) {
      await signIn(prompt: false);
    }
  }

  /// Pull to refresh on the leaderboard: a fresh list, or another try to sign in quietly.
  Future<void> reloadLeaderboard() async {
    if (state.status == LeaderboardStatus.ready) {
      await _load();
    } else if (state.status != LeaderboardStatus.notConfigured) {
      await signIn(prompt: false);
    }
  }

  // the list from the last load, without waiting; the spinner only before the very first load
  void _showCached() {
    final LeaderboardTopEntity? cached = _leaderboard.cached;
    emit(
      cached == null
          ? state.copyWith(status: LeaderboardStatus.loading)
          : state.copyWith(status: LeaderboardStatus.ready, top: cached),
    );
  }

  // checks in the background; an equal list changes nothing on screen (the state stays equal)
  Future<void> _load() => _check(_loadTop);

  Future<void> _loadTop() async {
    final Either<Failure, LeaderboardTopEntity> r = await _leaderboard.top();
    if (isClosed) {
      return;
    }
    r.match(_fail, (top) => emit(state.copyWith(status: LeaderboardStatus.ready, top: top)));
  }

  // with a list on screen, a failed check (offline, service down) keeps it; signed out, the screen asks to sign in
  void _fail(Failure f) {
    final LeaderboardStatus status = _statusOf(f);
    final bool keep =
        state.status == LeaderboardStatus.ready &&
        state.top != null &&
        (status == LeaderboardStatus.offline || status == LeaderboardStatus.unavailable);
    if (!keep) {
      emit(state.copyWith(status: status));
    }
  }

  LeaderboardStatus _statusOf(Failure f) => switch (f.type) {
    FailureType.notConfigured => LeaderboardStatus.notConfigured,
    FailureType.notSignedIn => LeaderboardStatus.notSignedIn,
    FailureType.serviceUnavailable => LeaderboardStatus.unavailable,
    _ => LeaderboardStatus.offline,
  };
}
