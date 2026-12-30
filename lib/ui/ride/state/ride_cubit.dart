import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '/app/achievements/domain/repositories/achievements_repository.dart';
import '/app/ads/domain/entities/ad_place.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/app/daily/domain/entities/daily_mission.dart';
import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/daily/domain/entities/missions_result_entity.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/garage/domain/entities/announcement_entity.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/app/haptics/domain/entities/haptic.dart';
import '/app/haptics/domain/repositories/haptics_repository.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/app/leaderboard/domain/entities/leaderboard_entry_entity.dart';
import '/app/leaderboard/domain/repositories/leaderboard_repository.dart';
import '/app/railway/domain/logic/vec.dart';
import '/app/review/domain/repositories/review_repository.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/events/ride_event.dart';
import '/app/ride/domain/logic/ride_bonus.dart';
import '/app/ride/domain/logic/ride_game.dart';
import '/app/ride/domain/logic/ride_summary.dart';
import '/app/scores/domain/entities/game_mode.dart';
import '/app/scores/domain/repositories/scores_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/sharing/domain/repositories/sharing_repository.dart';
import '/app/stats/domain/entities/player_stats_entity.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/core/diagnostics/diagnostics.dart';
import '/core/diagnostics/frame_watch.dart';
import '/core/error_handling/failure.dart';
import '/ui/ride/state/ride_rank.dart';
import '/ui/ride/state/ride_state.dart';
import '/ui/ride/state/ride_tip.dart';
import '/ui/ride/state/tutorial_step.dart';

/// Runs the ride simulation: the screen calls [tick] every frame and [tap] on a tap.
@injectable
class RideCubit extends Cubit<RideState> {
  RideCubit(
    this._sounds,
    this._scores,
    this._leaderboard,
    this._settings,
    this._haptics,
    this._stats,
    this._sharing,
    this._review,
    this._daily,
    this._achievements,
    this._ads,
    this._garage,
    this._junction,
    this._analytics,
    @factoryParam List<RideBonus>? extra,
  ) : _extra = extra ?? const [],
      super(const RideState()) {
    _adsChanged = _ads.changes.listen((_) => _updateGiftOffer());
    _start();
  }

  late final StreamSubscription<void> _adsChanged;

  /// "Gift for your stash" was offered this game (logged once).
  bool _giftOffered = false;

  final AudioRepository _sounds;
  final ScoresRepository _scores;
  final LeaderboardRepository _leaderboard;
  final SettingsRepository _settings;
  final HapticsRepository _haptics;
  final StatsRepository _stats;
  final SharingRepository _sharing;
  final ReviewRepository _review;
  final DailyRepository _daily;
  final AchievementsRepository _achievements;
  final AdsRepository _ads;
  final GarageRepository _garage;
  final JunctionRepository _junction;
  final AnalyticsRepository _analytics;

  /// The garage locomotive of this game.
  Locomotive loco = Locomotive.classic;

  /// Game time of the next station announcement (the first one right after the start), or null.
  double? _announceAt;
  bool _departing = true;

  /// Right stations this game (an announcement every 12th) and the game time of the last announcement.
  int _delivered = 0;
  double _announcedAt = -1e9;

  /// A bonus for the first game only (a shield from a rewarded ad on home).
  List<RideBonus> _extra;

  /// The stash when this game started (less what it used), the kinds used this game (one of each), the missions
  /// already done (a "Mission done!" note comes once each), and the game time of the last mission check.
  Map<GiftKind, int> _stash = const {};
  final Set<GiftKind> _stashUsed = {};
  Set<DailyMission> _missionsSeen = {};
  double _missionsAt = 0;

  /// Leaving the end screen (a full-screen ad may come first).
  bool _leaving = false;

  /// The rating window comes after a record, from this many games on.
  static const int _reviewFromGames = 5;

  /// Game time of the last right choice in the tutorial, and when its last guided junction and the rocket were over
  /// (then come the lives and the speedometer, a few seconds each).
  double? _praisedAt;
  double? _tutorialEndAt;
  static const double _praiseSeconds = 1.2;
  static const double _livesSeconds = 3.2;
  static const double _speedSeconds = 4;
  late RideGame game;

  /// Junction, game time and lever position before the last tap (lever swing).
  (int, double, int)? lastFlip;

  /// Car index → game time when its passengers changed.
  final Map<int, double> carFlash = {};

  /// Junction index → game time when its station was served.
  final Map<int, double> served = {};
  double? hurtAt;
  double _overAt = -1;

  /// Seconds left of each timed gift in the last frame, for the ticks of its last seconds.
  final Map<GiftKind, double> _fxLeft = {};

  /// A timed gift blinks and ticks once a second in its last this many seconds.
  static const double endingSeconds = 2;

  /// Game time of the next horn (every 18–35 s of play).
  double _hornAt = 0;
  final math.Random _rnd = math.Random();

  void _start() {
    final bool tutorial = !_settings.tutorialDone;
    // a shield from the rewarded ad on home goes into the first normal game (never into the tutorial)
    final List<RideBonus> bonus = tutorial ? const [] : _extra;
    _extra = const [];
    _stash = _daily.stash;
    _stashUsed.clear();
    _missionsSeen = {
      for (final MissionProgressEntity p in _daily.missions)
        if (p.done) p.mission,
    };
    _missionsAt = 0;
    _leaving = false;
    _giftOffered = false;
    loco = _garage.selected;
    game = RideGame(tutorial: tutorial, bonus: bonus, startKmh: loco.startKmh);
    FrameWatch.section('ride');
    Diagnostics.scene('ride', _scene);
    Diagnostics.log('ride', 'start loco=${loco.name} kmh=${loco.startKmh} tutorial=$tutorial bonus=${bonus.length}');
    _analytics.log(
      AnalyticsEvent.rideStart(
        rideN: _stats.stats.games + 1,
        loco: loco.name,
        shieldAd: bonus.isNotEmpty,
        tutorial: tutorial,
      ),
    );
    _announceAt = loco.chimes ? 1.8 : null;
    _departing = true;
    _delivered = 0;
    _announcedAt = -1e9;
    _praisedAt = null;
    _tutorialEndAt = null;
    lastFlip = null;
    carFlash.clear();
    served.clear();
    hurtAt = null;
    _fxLeft.clear();
    _overAt = -1;
    _hornAt = 8 + _rnd.nextDouble() * 10;
    emit(
      RideState(
        lives: game.lives,
        maxLives: game.cfg.lives,
        best: _scores.best(GameMode.ride),
        bannerId: state.bannerId,
        tipId: state.tipId,
        comboUpId: state.comboUpId,
        comboLostId: state.comboLostId,
        missionNoteId: state.missionNoteId,
      ),
    );
  }

  /// What the ride is doing right now, for crash and performance reports (read only when one is sent).
  Map<String, Object> _scene() => {
    'kmh': game.kmh,
    'px_s': game.speed.round(),
    'score': game.score,
    'junction': game.passed,
    'lives': game.lives,
    'time_s': game.time.round(),
    'x': game.headX.round(),
    'junctions_alive': game.junctions.length,
    'effects': [
      if (game.rocket) 'rocket',
      if (game.shield) 'shield',
      if (game.slow) 'slow',
      if (game.magnet) 'magnet',
      if (game.extra != null) 'car',
      if (game.tunnelAt(game.headX) != null) 'tunnel',
    ].join(','),
    'state': state.over ? 'over' : (state.paused ? 'paused' : 'riding'),
    'loco': loco.name,
  };

  // Our chime, then the line in the country's language (a moment later, when the chime has rung out).
  void _announce() {
    final bool departing = _departing;
    _announcedAt = game.time;
    _sounds.play(AudioSound.stationChime);
    final AnnouncementEntity? a = loco.announcement;
    if (a == null) {
      return;
    }
    _sounds.prepareAnnouncement();
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (!isClosed && !state.over && !state.paused) {
        _sounds.announce(a.language, departing ? a.departing : a.nextStation);
      }
    });
  }

  /// Skip the guided junctions; they never come back unless "Replay tutorial" is chosen.
  void skipTutorial() {
    game.tutorial = false;
    game.holding = null;
    _settings.setTutorialDone(true);
    _analytics.log(AnalyticsEvent.tutorialComplete());
    emit(state.copyWith(tutorialStep: TutorialStep.none));
  }

  void share(String text) => _sharing.share(text);

  /// While the tutorial holds: the car whose passengers want out and the sign row of their station (stage
  /// coordinates, moved by [shift]).
  (Rect car, Rect row)? tutorialPair(Offset shift) {
    final Junction? j = game.holding;
    if (j == null) {
      return null;
    }
    final double left = game.headX - game.cfg.trainX;
    final double rowH = game.signRowHeight(j.arms);
    final ({double x, double y, double height}) box = game.signBox(j);
    final TrackPoint car = game.carPositions()[game.cars.indexOf(j.stations[j.need]) + 1];
    return (
      Rect.fromCenter(
        center: Offset(car.x - left, car.y - 14),
        width: game.cfg.carLength + 12,
        height: 48,
      ).shift(shift),
      Rect.fromLTWH(
        box.x - left,
        box.y + RideGame.signPadding - 2 + rowH * j.need,
        RideGame.signWidth,
        rowH + 4,
      ).shift(shift),
    );
  }

  /// A tip the first time ever ([always]: every time). The tutorial has its own words: there only its own tip shows.
  RideState _tip(RideState s, RideTip tip, {bool always = false}) {
    if (game.tutorial && tip != RideTip.tutorialMiss) {
      return s;
    }
    if (!always) {
      if (_settings.tipSeen(tip.name)) {
        return s;
      }
      _settings.markTipSeen(tip.name);
    }
    return s.copyWith(tip: tip, tipId: s.tipId + 1);
  }

  TutorialStep _tutorialStep() {
    if (!game.tutorial) {
      return TutorialStep.none;
    }
    final Junction? h = game.holding;
    if (h != null) {
      return switch (h.tut) {
        1 => TutorialStep.match,
        2 => TutorialStep.anywhere,
        _ => TutorialStep.gift,
      };
    }
    if (game.rocket) {
      return TutorialStep.rocket;
    }
    final double? end = _tutorialEndAt;
    if (end != null) {
      return game.time - end < _livesSeconds ? TutorialStep.lives : TutorialStep.speed;
    }
    final double? praised = _praisedAt;
    if (praised != null && game.time - praised < _praiseSeconds) {
      return TutorialStep.praise;
    }
    final Junction? a = game.active;
    if (a != null && a.tut == 1 && a.lever != a.need) {
      return TutorialStep.start;
    }
    return a != null && a.tut == RideGame.tutorialOwnJunction && a.signT != null
        ? TutorialStep.yourTurn
        : TutorialStep.none;
  }

  // What a gift does, the first time ever it is taken; the tutorial has just shown the rocket.
  RideState _giftTip(RideState s, GiftKind kind) {
    if (game.tutorial) {
      _settings
        ..markTipSeen(RideTip.gift.name)
        ..markTipSeen(RideTip.rocket.name);
      return s;
    }
    return switch (kind) {
      GiftKind.life => s,
      GiftKind.rocket => _tip(s, RideTip.rocket),
      GiftKind.shield => _tip(s, RideTip.shield),
      GiftKind.slow => _tip(s, RideTip.slow),
      GiftKind.magnet => _tip(s, RideTip.magnet),
      GiftKind.car => _tip(s, RideTip.car),
    };
  }

  void restart() => _start();

  void pause() {
    if (!state.over && !state.offer) {
      Diagnostics.log('ride', 'pause at junction ${game.passed}');
      emit(state.copyWith(paused: true, missions: game.tutorial ? const [] : _daily.preview(game.summary)));
    }
  }

  /// A tap on a stash item at the bottom left: its effect starts now (one of each kind per game).
  Future<void> useStash(GiftKind kind) async {
    if (state.paused || state.over || _stashUsed.contains(kind) || (_stash[kind] ?? 0) <= 0) {
      return;
    }
    if (!game.useStash(kind) || !await _daily.useStash(kind)) {
      return;
    }
    _stashUsed.add(kind);
    _stash = _daily.stash;
  }

  // The stash slots for the HUD: kinds in the stash or used this game; none in the tutorial.
  List<StashSlot> _stashSlots() => game.tutorial
      ? const []
      : [
          for (final MapEntry<GiftKind, int> e in _stash.entries)
            if (e.value > 0 || _stashUsed.contains(e.key))
              StashSlot(
                e.key,
                e.value,
                used: _stashUsed.contains(e.key),
                ready: !_stashUsed.contains(e.key) && e.value > 0 && game.canUseStash(e.key),
              ),
        ];

  // Twice a second: a mission this game just finished shows "Mission done!" at once.
  RideState _missionCheck(RideState s) {
    if (game.tutorial || game.over || game.time - _missionsAt < 0.5) {
      return s;
    }
    _missionsAt = game.time;
    for (final MissionProgressEntity p in _daily.preview(game.summary)) {
      if (p.done && _missionsSeen.add(p.mission)) {
        _sounds.play(AudioSound.banner);
        _haptics.play(Haptic.gift);
        s = s.copyWith(missionNote: p, missionNoteId: s.missionNoteId + 1);
      }
    }
    return s;
  }

  void resume() {
    Diagnostics.log('ride', 'resume');
    emit(state.copyWith(paused: false));
  }

  /// Next track down (wrapping), or a given track ([arm], keyboard arrows).
  void tap([int? arm]) {
    if (state.paused || state.over || game.over) {
      return;
    }
    final Junction? j = game.active;
    if (j == null) {
      return;
    }
    final int from = j.lever;
    game.tap(arm);
    if (j.lever != from) {
      lastFlip = (j.index, game.time, from);
    }
  }

  /// A tap on a track or a sign row picks that track; anywhere else moves the lever to the next one.
  void tapAt(double x, double y) {
    final int? arm = game.armAt(x, y);
    // every tap in the breadcrumbs, so a glitch right after one can be matched to it
    Diagnostics.log(
      'tap',
      '${x.round()},${y.round()} → ${arm ?? 'next'} (junction ${game.active?.index}, ${game.kmh} km/h)',
    );
    tap(arm);
  }

  /// The score of the end screen counts up card by card.
  void flipSound() => _sounds.play(AudioSound.tick);

  /// Up/down arrow keys: one track up or down.
  void step(int delta) {
    final Junction? j = game.active;
    if (j != null) {
      tap((j.lever + delta).clamp(0, j.arms - 1));
    }
  }

  void tick(double dt, double wallClock) {
    final bool riding = !state.paused && !state.over && !game.over;
    _sounds
      ..music(on: riding)
      ..hum(on: riding && loco == Locomotive.maglev);
    if (state.paused || state.over) {
      return;
    }
    final Junction? held = game.holding;
    final Junction? ahead = game.active;
    game.update(dt);
    // tutorial: praise comes at once, when the right tap lets the train go or it takes the right track on its own
    if ((held != null && game.holding == null) ||
        (ahead != null && ahead.tut == RideGame.tutorialOwnJunction && ahead.locked == ahead.need)) {
      _praisedAt = game.time;
    }
    if (!game.over && game.time >= _hornAt) {
      _sounds.play(loco.horn);
      _hornAt = game.time + 18 + _rnd.nextDouble() * 17;
    }
    final double? at = _announceAt;
    if (!game.over && at != null && game.time >= at) {
      _announceAt = null;
      _announce();
      _departing = false;
    }
    RideState next = state;
    for (final RideEvent e in game.events) {
      switch (e) {
        case LeverMoved():
          _sounds.play(AudioSound.lever);
        case PassengersDelivered(:final int junction, :final int car, :final int multiplier):
          _sounds.play(AudioSound.values[AudioSound.ding1.index + multiplier.clamp(1, 5) - 1]);
          carFlash[car] = game.time;
          served[junction] = game.time;
          if (junction % 10 == 0) {
            Diagnostics.log('ride', 'junction $junction, ${game.kmh} km/h, score ${game.score}');
          }
          // now and then the next station is announced (at most once in 40 s)
          if (loco.chimes && ++_delivered % 12 == 0 && game.time - _announcedAt >= 40) {
            _announceAt = game.time + 0.7;
          }
        case SpeedBoosted():
          _sounds.play(AudioSound.boost);
          next = next.copyWith(boosts: next.boosts + 1);
        case ExtraCarLeft():
          _sounds.play(AudioSound.carLeft);
        case RocketEnded():
          break;
        case GiftTaken(:final GiftKind kind):
          _sounds.play(switch (kind) {
            GiftKind.life => AudioSound.gift,
            GiftKind.rocket => AudioSound.rocket,
            GiftKind.shield => AudioSound.shield,
            GiftKind.slow => AudioSound.slow,
            GiftKind.magnet => AudioSound.magnet,
            GiftKind.car => AudioSound.carJoin,
          });
          _haptics.play(Haptic.gift);
          next = _giftTip(next, kind);
          Diagnostics.log('ride', 'gift ${kind.name} at junction ${game.passed}, ${game.kmh} km/h');
        case ShieldSaved():
          _sounds.play(AudioSound.shieldPop);
          _haptics.play(Haptic.shieldSaved);
        case MagnetPulled():
          _sounds.play(AudioSound.magnet);
        case TrapSprung():
          _sounds.play(AudioSound.trap);
        case RoadworksAppeared():
          _sounds.play(AudioSound.warn);
          next = _tip(next, RideTip.roadworks);
        case RideLifeLost(:final RideLifeReason reason):
          _sounds.play(reason == RideLifeReason.wrongStation ? AudioSound.wrong : AudioSound.crash);
          _haptics.play(Haptic.lifeLost);
          Diagnostics.log('ride', 'life lost (${reason.name}) at junction ${game.passed}, ${game.kmh} km/h');
          hurtAt = game.time;
        case ComboUp(:final int multiplier):
          _sounds.play(AudioSound.values[AudioSound.combo2.index + multiplier.clamp(2, 5) - 2]);
          _haptics.play(Haptic.combo);
          next = next.copyWith(comboUpId: next.comboUpId + 1, bannerCombo: multiplier, bannerId: next.bannerId + 1);
          if (multiplier == 2) {
            next = _tip(next, RideTip.combo);
          }
        case ComboLost():
          _sounds.play(AudioSound.comboLost);
          next = next.copyWith(comboLostId: next.comboLostId + 1);
        case TutorialMiss():
          _sounds.play(AudioSound.wrong);
          next = _tip(next, RideTip.tutorialMiss, always: true);
        case SignSeen(:final Set<RideSight> sights):
          if (sights.contains(RideSight.tunnel)) {
            Diagnostics.log('ride', 'tunnel at junction ${game.passed}, ${game.kmh} km/h');
          }
          for (final RideSight sight in sights) {
            next = _tip(
              next,
              switch (sight) {
                RideSight.gift => RideTip.gift,
                RideSight.bait => RideTip.bait,
                RideSight.threeTracks => RideTip.threeTracks,
                RideSight.fourTracks => RideTip.fourTracks,
                RideSight.tunnel => RideTip.tunnel,
              },
              // in every tunnel: the junction behind it comes with less time (Nick, 26.12.)
              always: sight == RideSight.tunnel,
            );
          }
        case RideBanner(:final banner):
          _sounds.play(AudioSound.banner);
          next = next.copyWith(banner: banner, bannerCombo: 0, bannerId: next.bannerId + 1);
        case RideGameOver():
          _haptics.play(Haptic.gameOver);
          Diagnostics.log('ride', 'over: score ${game.score}, junction ${game.passed}, ${game.kmh} km/h');
          Diagnostics.log('perf', FrameWatch.summary());
          _overAt = wallClock;
        case RideRevived():
          Diagnostics.log('ride', 'revived');
          _overAt = -1;
          _sounds.play(AudioSound.gift);
      }
    }
    game.events.clear();
    // tutorial: done once the guided junctions and the rocket are behind; two short lines stay a few seconds more
    if (game.tutorial &&
        _tutorialEndAt == null &&
        !game.rocket &&
        !game.junctions.any((j) => j.tut > 0 && game.headX < j.join)) {
      _tutorialEndAt = game.time;
      _settings.setTutorialDone(true);
      _analytics.log(AnalyticsEvent.tutorialComplete());
    }
    if (game.tutorial && _tutorialEndAt != null && game.time - _tutorialEndAt! > _livesSeconds + _speedSeconds) {
      game.tutorial = false;
    }
    next = _missionCheck(next).copyWith(
      stash: _stashSlots(),
      score: game.score,
      lives: game.lives,
      multiplier: game.multiplier,
      comboSeg: game.multiplier >= game.cfg.comboMax ? game.cfg.comboEvery : game.streak % game.cfg.comboEvery,
      tutorialStep: _tutorialStep(),
      effects: _effects(),
      kmh: game.kmh,
      canBoost: game.canBoost,
      stageIdx: game.stageIdx,
      junctions: game.passed - game.first,
      showHint: !game.tutorial && game.time < 9 && game.delivered == 0,
    );
    if (next != state) {
      emit(next);
    }
    if (_overAt >= 0 && wallClock - _overAt > 1.1) {
      _overAt = -2;
      // once per game, never in the tutorial, and only with an ad ready to play
      if (!game.tutorial && !game.revived && _ads.rewardedReady) {
        _analytics.log(AnalyticsEvent.rewardOffer(place: AdPlace.continueRide.key, ready: true));
        emit(state.copyWith(offer: true));
      } else {
        _finish();
      }
    }
  }

  // Every timed gift that runs now, in a fixed order. One soft tick when the time left passes 2 s and 1 s.
  List<EffectTimer> _effects() {
    final ExtraCar? ex = game.extra;
    final bool carOn = ex != null && !ex.leaving && ex.delivering == null;
    final List<(GiftKind, double?, double)> all = [
      (GiftKind.rocket, game.rocket ? game.rocketLeft : null, game.cfg.rocketDuration),
      (GiftKind.shield, game.shield ? game.shieldLeft : null, game.cfg.shieldDuration),
      (GiftKind.slow, game.slow ? game.slowLeft : null, game.cfg.slowDuration),
      (GiftKind.magnet, game.magnet ? game.magnetLeft : null, game.cfg.magnetDuration),
      (GiftKind.car, carOn ? math.max(0.0, ex.until - game.time) : null, game.cfg.carDuration),
    ];
    final List<EffectTimer> out = [];
    for (final (GiftKind kind, double? left, double total) in all) {
      final double? prev = _fxLeft[kind];
      if (left != null && prev != null && left > 0 && left.ceil() < prev.ceil() && left.ceil() <= endingSeconds) {
        _sounds.play(AudioSound.tick);
      }
      if (left == null) {
        _fxLeft.remove(kind);
        continue;
      }
      _fxLeft[kind] = left;
      out.add(EffectTimer(kind, _left(left, total), ending: left <= endingSeconds));
    }
    return out;
  }

  /// How long "Continue with 1 life" stays on screen.
  Duration get continueOffer => _ads.continueOffer;

  /// "Continue with 1 life": a rewarded ad, then the same game goes on (combo from zero, a short shield).
  Future<void> acceptContinue() async {
    if (!state.offer) {
      return;
    }
    emit(state.copyWith(offer: false));
    final bool earned = await _ads.showRewarded(AdPlace.continueRide);
    if (isClosed) {
      return;
    }
    if (earned && game.revive()) {
      emit(state.copyWith(paused: false));
    } else {
      _finish();
    }
  }

  void declineContinue() {
    if (state.offer) {
      emit(state.copyWith(offer: false));
      _finish();
    }
  }

  /// Leaves the end screen ([next]: play again or the menu); a full-screen ad comes first when one is due.
  Future<void> leave(void Function() next) async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    await _ads.showInterstitialIfDue(games: _stats.stats.games);
    if (!isClosed) {
      next();
    }
  }

  // "Gift for your stash" on the end screen: never after the tutorial game, only with an ad ready and some left today.
  void _updateGiftOffer() {
    if (isClosed || !state.over || state.gift != null || _leaving) {
      return;
    }
    final bool on = !game.tutorial && _ads.rewardedReady && _ads.endGiftsLeftToday > 0;
    if (on && !_giftOffered) {
      _giftOffered = true;
      _analytics.log(AnalyticsEvent.rewardOffer(place: AdPlace.endGift.key, ready: true));
    }
    if (on != state.giftOffer) {
      emit(state.copyWith(giftOffer: on));
    }
  }

  /// "Gift for your stash": a rewarded ad, then one random stash item (shield, magnet or extra car).
  Future<void> takeGift() async {
    if (!state.giftOffer || _leaving) {
      return;
    }
    emit(state.copyWith(giftOffer: false));
    final bool earned = await _ads.showRewarded(AdPlace.endGift);
    if (isClosed) {
      return;
    }
    if (!earned) {
      _updateGiftOffer();
      return;
    }
    final GiftKind kind = await _daily.giftToStash();
    await _ads.endGiftUsed();
    if (!isClosed) {
      emit(state.copyWith(gift: () => kind, giftOffer: false));
    }
  }

  /// Revenue of one impression of the banner on the end screen.
  void bannerPaid(int valueMicros, String currency, String precision) =>
      _ads.bannerPaid(place: 'ride_end', valueMicros: valueMicros, currency: currency, precision: precision);

  /// A tap on the speedometer.
  void boost() {
    if (!state.paused && !state.over) {
      game.boostTap();
    }
  }

  // Time left as 0..1 in steps of 1/20, so the HUD rebuilds only now and then.
  double _left(double left, double total) => left <= 0 ? 0 : (left / total * 20).ceil() / 20;

  @override
  Future<void> close() {
    Diagnostics.log('perf', FrameWatch.summary());
    Diagnostics.scene('ride', null);
    FrameWatch.section('app');
    _adsChanged.cancel();
    _ads.hold(on: false);
    _sounds
      ..music(on: false)
      ..hum(on: false)
      ..stopAnnouncement();
    return super.close();
  }

  Future<void> _finish() async {
    final int prevBest = _scores.best(GameMode.ride);
    final bool record = (await _scores.submit(GameMode.ride, game.score)).getOrElse((_) => false);
    final RideSummary summary = game.summary;
    await _stats.record(PlayerStatsEntity.ofGame(summary));
    // a new player's first game is over: the ads may start now
    _ads.hold(on: false);
    await _ads.gameEnded();
    final List<MissionProgressEntity> before = _daily.missions;
    final MissionsResultEntity missions = await _daily.recordGame(summary);
    // achievements go out at the end of a game, never during a ride; Google shows its own popup
    _achievements.report(summary, _stats.stats);
    // new locomotives whose milestone this game reached
    final List<Locomotive> fresh = await _garage.unlock(
      GarageProgress.of(_stats.stats, stars: _daily.stars, week: _daily.weekDone, junction: _junction.chaptersCleared),
    );
    _analytics
      ..log(
        AnalyticsEvent.rideEnd(
          rideN: _stats.stats.games,
          score: game.score,
          topSpeed: game.maxKmh,
          junctions: summary.junctionsPassed,
          seconds: summary.seconds.round(),
          end: game.lastLoss?.reason.name ?? 'other',
          continued: game.revived,
          stashUsed: _stashUsed.length,
          comboMax: game.bestStreak,
          newBest: record,
        ),
      )
      ..setRides(_stats.stats.games);
    for (final MissionProgressEntity m in missions.done) {
      _analytics.log(
        AnalyticsEvent.missionDone(
          mission: m.mission.name,
          tier: const ['easy', 'medium', 'hard'][m.pick.tier],
          stars: m.stars,
        ),
      );
    }
    for (final Locomotive l in fresh) {
      _analytics.log(AnalyticsEvent.locoUnlock(l.name));
    }
    // Sent now, or kept and sent when the internet is back; the game never waits for it.
    final Future<void> sent = _leaderboard.submit(score: game.score, topKmh: game.maxKmh, loco: loco);
    emit(
      state.copyWith(
        over: true,
        paused: false,
        loss: game.lastLoss,
        isRecord: record,
        best: _scores.best(GameMode.ride),
        prevBest: prevBest,
        bestStreak: game.bestStreak,
        maxKmh: game.maxKmh,
        missionsBefore: before,
        missionsAfter: _daily.missions,
        missionBonus: () => missions.bonus,
        newLocos: fresh,
        rank: RideRank(status: record && _leaderboard.isConfigured ? RankStatus.waiting : RankStatus.none),
        adBanner: () => game.tutorial ? null : _ads.bannerUnit,
      ),
    );
    _updateGiftOffer();
    if (!record) {
      return;
    }
    _haptics.play(Haptic.record);
    if (_stats.stats.games >= _reviewFromGames) {
      Future<void>.delayed(const Duration(milliseconds: 2600), _review.askForReview);
    }
    if (_leaderboard.isConfigured) {
      final RideRank rank = await _rankAfter(sent, game.score);
      if (!isClosed && state.over) {
        emit(state.copyWith(rank: rank));
      }
    }
  }

  /// Where [score] stands on the all-time list once it is sent (at most a few seconds of waiting).
  Future<RideRank> _rankAfter(Future<void> sent, int score) async {
    // Not `sent.timeout(onTimeout: () {})`: [sent] is really a Future<Either<..>>, and a callback that returns
    // nothing fails its type check at runtime (a crash at the end of a game in 1.0.0 (6)).
    await Future.any<void>([sent, Future<void>.delayed(const Duration(seconds: 3))]);
    final rows = await _leaderboard.top().timeout(
      const Duration(seconds: 4),
      onTimeout: () => left(const Failure(FailureType.network)),
    );
    return rows.fold(
      (f) => RideRank(status: f.type == FailureType.notSignedIn ? RankStatus.signedOut : RankStatus.offline),
      (top) {
        final RideRank rank = rankIn(top.entries, score);
        final LeaderboardEntryEntity? me = top.me;
        // outside the top 20: Play Games knows the exact place of this score once it is the player's best
        if (rank.status == RankStatus.belowList && top.meBelow && me != null && me.score == score && me.rank > 0) {
          return RideRank(status: RankStatus.ranked, rank: me.rank);
        }
        return rank;
      },
    );
  }

  /// Rank of [score] in [list] (best first), and the points to the place above.
  static RideRank rankIn(List<LeaderboardEntryEntity> list, int score) {
    if (list.isEmpty) {
      return const RideRank(status: RankStatus.offline);
    }
    int i = list.indexWhere((e) => e.isMe);
    if (i < 0) {
      // not loaded yet: place it by points (a tie keeps the earlier score ahead)
      i = list.where((e) => e.score >= score).length;
      if (i >= list.length) {
        return RideRank(status: RankStatus.belowList, rank: list.last.rank, behind: list.last.score - score);
      }
    }
    final int rank = i < list.length && list[i].isMe ? list[i].rank : (i == 0 ? 1 : list[i - 1].rank + 1);
    return RideRank(status: RankStatus.ranked, rank: rank, behind: i == 0 ? null : list[i - 1].score - score);
  }
}
