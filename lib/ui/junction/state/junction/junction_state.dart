import 'package:equatable/equatable.dart';

import '/app/endless/domain/events/endless_event.dart';
import '/app/garage/domain/entities/locomotive.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/ride/domain/entities/gift_kind.dart';

/// What the HUD and the overlays of a Junction level show. The track is drawn straight from the simulation.
class JunctionState extends Equatable {
  const JunctionState({
    required this.level,
    this.counted = 0,
    this.lives = 3,
    this.bannerId = 0,
    this.swapId = 0,
    this.swapBorrow,
    this.swapBack = false,
    this.swapShuffle = false,
    this.paused = false,
    this.offer = false,
    this.over = false,
    this.won = false,
    this.stars = 0,
    this.continued = false,
    this.loss,
    this.gifts = const [],
    this.doubled = false,
    this.doubleOffer = false,
    this.canSkip = false,
    this.newLocos = const [],
    this.bonus = const [],
    this.extraOpened = false,
    this.next,
  });

  final JunctionLevel level;
  final int counted;
  final int lives;

  /// Changes when the level's start banner should pop up.
  final int bannerId;

  /// Grows with every announced station change (its banner pops up).
  final int swapId;

  /// The colour two stations take in the announced change (null: two stations swap).
  final TrainColor? swapBorrow;

  /// The announced change takes the stations back.
  final bool swapBack;

  /// The announced change moves every free station (more than two).
  final bool swapShuffle;
  final bool paused;

  /// "Continue with 1 life" is on screen.
  final bool offer;
  final bool over;
  final bool won;
  final int stars;
  final bool continued;
  final EndlessLoss? loss;

  /// Stash items this clear gave (empty on a replay).
  final List<GiftKind> gifts;
  final bool doubled;

  /// "Double the gifts" can be offered (a rewarded ad is ready).
  final bool doubleOffer;

  /// Three fails in a row: "Skip this level" for a rewarded ad.
  final bool canSkip;
  final List<Locomotive> newLocos;
  final List<GiftKind> bonus;
  final bool extraOpened;

  /// The level after this one (null for the daily level).
  final JunctionLevel? next;

  JunctionState copyWith({
    int? counted,
    int? lives,
    int? bannerId,
    int? swapId,
    TrainColor? Function()? swapBorrow,
    bool? swapBack,
    bool? swapShuffle,
    bool? paused,
    bool? offer,
    bool? over,
    bool? won,
    int? stars,
    bool? continued,
    EndlessLoss? Function()? loss,
    List<GiftKind>? gifts,
    bool? doubled,
    bool? doubleOffer,
    bool? canSkip,
    List<Locomotive>? newLocos,
    List<GiftKind>? bonus,
    bool? extraOpened,
  }) => JunctionState(
    level: level,
    counted: counted ?? this.counted,
    lives: lives ?? this.lives,
    bannerId: bannerId ?? this.bannerId,
    swapId: swapId ?? this.swapId,
    swapBorrow: swapBorrow != null ? swapBorrow() : this.swapBorrow,
    swapBack: swapBack ?? this.swapBack,
    swapShuffle: swapShuffle ?? this.swapShuffle,
    paused: paused ?? this.paused,
    offer: offer ?? this.offer,
    over: over ?? this.over,
    won: won ?? this.won,
    stars: stars ?? this.stars,
    continued: continued ?? this.continued,
    loss: loss != null ? loss() : this.loss,
    gifts: gifts ?? this.gifts,
    doubled: doubled ?? this.doubled,
    doubleOffer: doubleOffer ?? this.doubleOffer,
    canSkip: canSkip ?? this.canSkip,
    newLocos: newLocos ?? this.newLocos,
    bonus: bonus ?? this.bonus,
    extraOpened: extraOpened ?? this.extraOpened,
    next: next,
  );

  @override
  List<Object?> get props => [
    level,
    counted,
    lives,
    bannerId,
    swapId,
    swapBorrow,
    swapBack,
    swapShuffle,
    paused,
    offer,
    over,
    won,
    stars,
    continued,
    loss,
    gifts,
    doubled,
    doubleOffer,
    canSkip,
    newLocos,
    bonus,
    extraOpened,
    next,
  ];
}
