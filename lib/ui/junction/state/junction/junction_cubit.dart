import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/entities/ad_place.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/events/analytics_event.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';
import '/app/audio/domain/entities/audio_sound.dart';
import '/app/audio/domain/repositories/audio_repository.dart';
import '/app/daily/domain/repositories/daily_repository.dart';
import '/app/endless/domain/events/endless_event.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/app/endless/domain/logic/endless_game.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/garage/domain/logic/garage_progress.dart';
import '/app/garage/domain/repositories/garage_repository.dart';
import '/app/junction/domain/entities/junction_record_entity.dart';
import '/app/junction/domain/logic/junction_game.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/app/junction/domain/repositories/junction_repository.dart';
import '/app/stats/domain/repositories/stats_repository.dart';
import '/ui/junction/state/junction/junction_state.dart';

/// One Junction level: the screen calls [tick] every frame and [tapAt] on a tap. At the end the level is saved, its
/// gifts go into the ride stash and a cleared chapter unlocks its locomotive. Rewarded ads only when the player picks
/// one (continue with 1 life, double the gifts, skip after 3 fails); a full-screen ad only when leaving the end screen,
/// by the same rules and counter as the ride.
@injectable
class JunctionCubit extends Cubit<JunctionState> {
  JunctionCubit(
    this._sounds,
    this._junction,
    this._daily,
    this._garage,
    this._stats,
    this._ads,
    this._analytics,
    @factoryParam JunctionLevel? level,
  ) : super(JunctionState(level: level ?? JunctionLevels.byNumber(1), next: _after(level))) {
    _adsChanged = _ads.changes.listen((_) => _updateDouble());
    _start();
  }

  final AudioRepository _sounds;
  final JunctionRepository _junction;
  final DailyRepository _daily;
  final GarageRepository _garage;
  final StatsRepository _stats;
  final AdsRepository _ads;
  final AnalyticsRepository _analytics;
  late final StreamSubscription<void> _adsChanged;
  late JunctionGame game;

  /// Wall clock seconds, for lever swings and pulses.
  double now = 0;
  final Map<String, (double, int)> flips = {};

  /// When the ice on a switch was broken (wall clock seconds), for its shards.
  final Map<String, double> broken = {};
  double _overAt = -1;
  double _wonAt = -1;
  bool _leaving = false;

  static JunctionLevel? _after(JunctionLevel? l) =>
      l == null ? JunctionLevels.byNumber(2) : (l.daily ? null : JunctionLevels.byNumber(l.number + 1));

  void _start([JunctionLevel? level]) {
    final JunctionLevel lv = level ?? state.level;
    game = JunctionGame(lv);
    flips.clear();
    broken.clear();
    _overAt = -1;
    _wonAt = -1;
    _leaving = false;
    emit(
      JunctionState(
        level: lv,
        lives: game.sim.lives,
        bannerId: state.bannerId + 1,
        next: level == null ? state.next : _after(lv),
      ),
    );
  }

  void restart() => _start();

  /// Plays [level] on the same screen (the next level, or the one after a skipped one).
  void play(JunctionLevel level) => _start(level);

  /// How dark it is now (night and dusk levels), 0 to 1.
  double get night => game.level.nightAt(game.sim.time);

  void pause() {
    if (!state.over && !state.offer) {
      emit(state.copyWith(paused: true));
    }
  }

  void resume() => emit(state.copyWith(paused: false));

  void tapAt(double x, double y) {
    if (state.paused || state.over || state.offer || game.lost || game.won) {
      return;
    }
    final String? sw = game.sim.map.switchAt(x, y, 48);
    if (sw != null) {
      game.sim.tap(sw);
    }
  }

  void tick(double dt, double wallClock) {
    now = wallClock;
    if (state.paused || state.over || state.offer) {
      return;
    }
    game.update(dt);
    final EndlessGame sim = game.sim;
    final bool exclusive = sim.trains.any((t) => t.type == TrainType.fast && t.state == TrainState.run);
    for (final EndlessEvent e in sim.events) {
      switch (e) {
        case SwitchFlipped(:final String switchId):
          flips[switchId] = (wallClock, 1 - (sim.switches[switchId] ?? 0));
          if (!exclusive) {
            _sounds.play(AudioSound.lever);
          }
        case IceBroken(:final String switchId):
          broken[switchId] = wallClock;
          _sounds.play(AudioSound.shieldPop);
        case TrainLeft():
          if (!exclusive) {
            _sounds.play(AudioSound.whistle);
          }
        case ExpressAnnounced():
          _sounds.play(AudioSound.express);
        case TrainDelivered(:final bool gold):
          if (!exclusive) {
            _sounds.play(gold ? AudioSound.gift : AudioSound.ding1);
          }
        case EndlessLifeLost(:final LifeReason reason):
          if (!exclusive) {
            _sounds.play(reason == LifeReason.crash ? AudioSound.crash : AudioSound.wrong);
          }
        case EndlessBanner():
          if (!exclusive) {
            _sounds.play(AudioSound.banner);
          }
        case EndlessGameOver():
          _overAt = wallClock;
      }
    }
    sim.events.clear();
    if (game.won && _wonAt < 0) {
      _wonAt = wallClock;
      _sounds.play(AudioSound.banner);
    }
    final bool announced = game.announcements > state.swapId;
    if (announced) {
      _sounds.play(AudioSound.banner);
    }
    final JunctionState next = state.copyWith(
      counted: game.counted.clamp(0, state.level.goal),
      lives: sim.lives,
      swapId: game.announcements,
      swapBorrow: announced ? () => game.change?.borrowed : null,
      swapBack: announced ? game.phase == ChangePhase.back : null,
      swapShuffle: announced ? (game.change?.shuffle ?? false) : null,
    );
    if (next != state) {
      emit(next);
    }
    if (_overAt >= 0 && wallClock - _overAt > 1.1) {
      _overAt = -2;
      _lost();
    }
    if (_wonAt >= 0 && wallClock - _wonAt > 1.2) {
      _wonAt = -2;
      _finish(won: true);
    }
  }

  // Out of lives: "continue with 1 life" once per level, when an ad is ready.
  void _lost() {
    if (!game.revived && _ads.enabled && _ads.rewardedReady) {
      _analytics.log(AnalyticsEvent.rewardOffer(place: AdPlace.junctionContinue.key, ready: true));
      emit(state.copyWith(offer: true));
    } else {
      _finish(won: false);
    }
  }

  Duration get continueOffer => _ads.continueOffer;

  Future<void> acceptContinue() async {
    if (!state.offer) {
      return;
    }
    emit(state.copyWith(offer: false, paused: true));
    final bool earned = await _ads.showRewarded(AdPlace.junctionContinue);
    if (isClosed) {
      return;
    }
    if (earned && game.revive()) {
      emit(state.copyWith(paused: false, lives: game.sim.lives));
    } else {
      emit(state.copyWith(paused: false));
      _finish(won: false);
    }
  }

  /// "Try again for 3 stars" on the continue offer: the fail is recorded, then the level starts over.
  Future<void> retryInstead() async {
    if (!state.offer) {
      return;
    }
    emit(state.copyWith(offer: false));
    await _finish(won: false);
    if (!isClosed) {
      await leave(restart);
    }
  }

  void declineContinue() {
    if (state.offer) {
      emit(state.copyWith(offer: false));
      _finish(won: false);
    }
  }

  Future<void> _finish({required bool won}) async {
    final JunctionLevel level = state.level;
    final int stars = won ? game.stars : 0;
    final JunctionRecordEntity rec = await _junction.record(level, won: won, stars: stars);
    await _daily.addToStash([...rec.gifts, ...rec.bonus]);
    // a new player's first game is over: the ads may start now
    _ads.hold(on: false);
    await _ads.gameEnded();
    final List<Locomotive> fresh = rec.chapterDone == null
        ? const []
        : await _garage.unlock(
            GarageProgress.of(
              _stats.stats,
              stars: _daily.stars,
              week: _daily.weekDone,
              junction: _junction.chaptersCleared,
            ),
          );
    _analytics.log(
      AnalyticsEvent.junctionEnd(
        level: level.number,
        won: won,
        stars: stars,
        seconds: game.sim.time.round(),
        continued: game.revived,
        twist: level.boss ? 'boss' : (level.twists.isEmpty ? 'plain' : level.twists.first.name),
      ),
    );
    for (final Locomotive l in fresh) {
      _analytics.log(AnalyticsEvent.locoUnlock(l.name));
    }
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        over: true,
        won: won,
        stars: stars,
        continued: game.revived,
        loss: () => game.sim.lastLoss,
        gifts: rec.gifts,
        bonus: rec.bonus,
        newLocos: fresh,
        extraOpened: rec.extraOpened,
        canSkip: !won && !level.daily && _junction.fails(level.number) >= 3,
      ),
    );
    _updateDouble();
  }

  void _updateDouble() {
    if (isClosed) {
      return;
    }
    final bool on = state.over && state.gifts.isNotEmpty && !state.doubled && _ads.rewardedReady;
    if (on != state.doubleOffer) {
      if (on) {
        _analytics.log(AnalyticsEvent.rewardOffer(place: AdPlace.junctionDouble.key, ready: true));
      }
      emit(state.copyWith(doubleOffer: on));
    }
  }

  /// "Double the gifts": a rewarded ad, then the same gifts again.
  Future<void> doubleGifts() async {
    if (!state.doubleOffer || _leaving) {
      return;
    }
    emit(state.copyWith(doubleOffer: false));
    final bool earned = await _ads.showRewarded(AdPlace.junctionDouble);
    if (isClosed) {
      return;
    }
    if (earned) {
      await _daily.addToStash(state.gifts);
      if (!isClosed) {
        emit(state.copyWith(doubled: true));
      }
    } else {
      _updateDouble();
    }
  }

  /// "Skip this level" after 3 fails: a rewarded ad, then the next level starts.
  Future<void> skip() async {
    if (!state.canSkip || _leaving) {
      return;
    }
    final bool earned = await _ads.showRewarded(AdPlace.junctionSkip);
    if (earned) {
      await _junction.skip(state.level.number);
    }
    if (earned && !isClosed && state.next != null) {
      _start(state.next);
    }
  }

  /// Rewarded ads can be offered on this phone (consent given, SDK running).
  bool get adsOn => _ads.enabled;

  /// Leaves the end screen ([next]: the next level, again or the levels); a full-screen ad comes first when one is
  /// due (the ride's rules, counted over rides and Junction levels together).
  Future<void> leave(void Function() next) async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    await _ads.showInterstitialIfDue(games: _stats.stats.games + _junction.games);
    if (!isClosed) {
      next();
    }
  }

  @override
  Future<void> close() {
    _adsChanged.cancel();
    _ads.hold(on: false);
    return super.close();
  }
}
