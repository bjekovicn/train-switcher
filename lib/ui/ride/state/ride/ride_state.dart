import 'package:equatable/equatable.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/railway/domain/entities/game_banner.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/ride_event.dart';
import '/ui/ride/state/ride/ride_rank.dart';
import '/ui/ride/state/ride/ride_tip.dart';

/// What the HUD and the overlays show. The track itself is drawn straight from the simulation.
class RideState extends Equatable {
  const RideState({
    this.score = 0,
    this.lives = 3,
    this.maxLives = 3,
    this.multiplier = 1,
    this.stageIdx = 0,
    this.junctions = 0,
    this.banner,
    this.bannerId = 0,
    this.paused = false,
    this.over = false,
    this.loss,
    this.best = 0,
    this.isRecord = false,
    this.showHint = true,
    this.effects = const [],
    this.kmh = 0,
    this.canBoost = false,
    this.boosts = 0,
    this.maxKmh = 0,
    this.comboSeg = 0,
    this.comboUpId = 0,
    this.comboLostId = 0,
    this.bannerCombo = 0,
    this.tip,
    this.tipId = 0,
    this.tutorialStep = 0,
    this.prevBest = 0,
    this.bestStreak = 0,
    this.rank = const RideRank(),
    this.missionsBefore = const [],
    this.missionsAfter = const [],
    this.missionBonus,
    this.missions = const [],
    this.missionNote,
    this.missionNoteId = 0,
    this.stash = const [],
    this.newLocos = const [],
    this.offer = false,
    this.giftOffer = false,
    this.gift,
    this.adBanner,
    this.intro = false,
  });

  final int score;
  final int lives;
  final int maxLives;
  final int multiplier;
  final int stageIdx;
  final int junctions;
  final GameBanner? banner;
  final int bannerId;
  final bool paused;
  final bool over;
  final RideLoss? loss;
  final int best;
  final bool isRecord;
  final bool showHint;

  /// Timed gifts running now, in a fixed order (rocket, shield, slow motion, magnet, extra car).
  final List<EffectTimer> effects;

  /// Speedometer: km/h now, whether a tap still adds speed, taps so far, top speed of the game.
  final int kmh;
  final bool canBoost;
  final int boosts;
  final int maxKmh;

  /// Dashes filled on the combo badge toward the next multiplier (all of them at the top).
  final int comboSeg;

  /// Bumped when the combo goes up / is lost (the badge animates).
  final int comboUpId;
  final int comboLostId;

  /// The banner shows "Combo xN!" when > 0, else [banner].
  final int bannerCombo;

  final RideTip? tip;
  final int tipId;

  /// 0 = no tutorial; 1 = tap the sign row, 2 = tap anywhere, 3 = on your own, 4 = the speedometer, 5 = a gift on the right track.
  final int tutorialStep;

  /// Game over: the best before this game, and the longest streak of this game.
  final int prevBest;
  final int bestStreak;
  final RideRank rank;

  /// Today's missions before and after this game (bars on the end screen), and the stash item for finishing all
  /// three (null when not now).
  final List<MissionProgressEntity> missionsBefore;
  final List<MissionProgressEntity> missionsAfter;
  final GiftKind? missionBonus;

  /// Today's missions as they stand during this game (on the pause screen).
  final List<MissionProgressEntity> missions;

  /// A mission this game just finished ("Mission done!" for a moment), and a counter that changes with each one.
  final MissionProgressEntity? missionNote;
  final int missionNoteId;

  /// The stash at the bottom left of the ride: what is in it and what can be turned on now.
  final List<StashSlot> stash;

  /// Locomotives this game unlocked (a card on the end screen).
  final List<Locomotive> newLocos;

  /// Out of lives: "Continue with 1 life" (a rewarded ad) is offered for a few seconds.
  final bool offer;

  /// End screen: "Gift for your stash" (a rewarded ad) is offered, the stash item it gave, and the banner ad unit at
  /// the bottom (null for none).
  final bool giftOffer;
  final GiftKind? gift;
  final String? adBanner;

  /// Before the tutorial: the short text about the game is on screen and the train waits.
  final bool intro;

  RideState copyWith({
    int? score,
    int? lives,
    int? multiplier,
    int? stageIdx,
    int? junctions,
    GameBanner? banner,
    int? bannerId,
    bool? paused,
    bool? over,
    RideLoss? loss,
    int? best,
    bool? isRecord,
    bool? showHint,
    List<EffectTimer>? effects,
    int? kmh,
    bool? canBoost,
    int? boosts,
    int? maxKmh,
    int? comboSeg,
    int? comboUpId,
    int? comboLostId,
    int? bannerCombo,
    RideTip? tip,
    int? tipId,
    int? tutorialStep,
    int? prevBest,
    int? bestStreak,
    RideRank? rank,
    List<MissionProgressEntity>? missionsBefore,
    List<MissionProgressEntity>? missionsAfter,
    GiftKind? Function()? missionBonus,
    List<MissionProgressEntity>? missions,
    MissionProgressEntity? missionNote,
    int? missionNoteId,
    List<StashSlot>? stash,
    List<Locomotive>? newLocos,
    bool? offer,
    bool? giftOffer,
    GiftKind? Function()? gift,
    String? Function()? adBanner,
    bool? intro,
  }) => RideState(
    score: score ?? this.score,
    lives: lives ?? this.lives,
    maxLives: maxLives,
    multiplier: multiplier ?? this.multiplier,
    stageIdx: stageIdx ?? this.stageIdx,
    junctions: junctions ?? this.junctions,
    banner: banner ?? this.banner,
    bannerId: bannerId ?? this.bannerId,
    paused: paused ?? this.paused,
    over: over ?? this.over,
    loss: loss ?? this.loss,
    best: best ?? this.best,
    isRecord: isRecord ?? this.isRecord,
    showHint: showHint ?? this.showHint,
    effects: effects ?? this.effects,
    kmh: kmh ?? this.kmh,
    canBoost: canBoost ?? this.canBoost,
    boosts: boosts ?? this.boosts,
    maxKmh: maxKmh ?? this.maxKmh,
    comboSeg: comboSeg ?? this.comboSeg,
    comboUpId: comboUpId ?? this.comboUpId,
    comboLostId: comboLostId ?? this.comboLostId,
    bannerCombo: bannerCombo ?? this.bannerCombo,
    tip: tip ?? this.tip,
    tipId: tipId ?? this.tipId,
    tutorialStep: tutorialStep ?? this.tutorialStep,
    prevBest: prevBest ?? this.prevBest,
    bestStreak: bestStreak ?? this.bestStreak,
    rank: rank ?? this.rank,
    missionsBefore: missionsBefore ?? this.missionsBefore,
    missionsAfter: missionsAfter ?? this.missionsAfter,
    missionBonus: missionBonus == null ? this.missionBonus : missionBonus(),
    missions: missions ?? this.missions,
    missionNote: missionNote ?? this.missionNote,
    missionNoteId: missionNoteId ?? this.missionNoteId,
    stash: stash ?? this.stash,
    newLocos: newLocos ?? this.newLocos,
    offer: offer ?? this.offer,
    giftOffer: giftOffer ?? this.giftOffer,
    gift: gift == null ? this.gift : gift(),
    adBanner: adBanner == null ? this.adBanner : adBanner(),
    intro: intro ?? this.intro,
  );

  @override
  List<Object?> get props => [
    score,
    lives,
    maxLives,
    multiplier,
    stageIdx,
    junctions,
    banner,
    bannerId,
    effects,
    kmh,
    canBoost,
    boosts,
    maxKmh,
    paused,
    over,
    loss,
    best,
    isRecord,
    showHint,
    comboSeg,
    comboUpId,
    comboLostId,
    bannerCombo,
    tip,
    tipId,
    tutorialStep,
    prevBest,
    bestStreak,
    rank,
    missionsBefore,
    missionsAfter,
    missionBonus,
    missions,
    missionNote,
    missionNoteId,
    stash,
    newLocos,
    offer,
    giftOffer,
    gift,
    adBanner,
    intro,
  ];
}

/// One timed gift on the HUD: how much of its time is left, and whether it is about to end.
class EffectTimer extends Equatable {
  const EffectTimer(this.kind, this.left, {this.ending = false});

  final GiftKind kind;

  /// 0..1, in steps of 1/20 so the HUD rebuilds only now and then. A rocket stays at 0 until the next split.
  final double left;

  /// The last [RideCubit.endingSeconds] s: the chip blinks.
  final bool ending;

  @override
  List<Object?> get props => [kind, left, ending];
}

/// One kind in the ride's stash: how many are left, whether one was used this game (one of each per game) and
/// whether a tap would turn it on now.
class StashSlot extends Equatable {
  const StashSlot(this.kind, this.count, {this.used = false, this.ready = false});

  final GiftKind kind;
  final int count;
  final bool used;
  final bool ready;

  @override
  List<Object?> get props => [kind, count, used, ready];
}
