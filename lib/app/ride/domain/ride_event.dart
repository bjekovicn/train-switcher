import '/app/common/domain/game_banner.dart';
import '/app/common/domain/train_color.dart';

enum RideLifeReason { wrongStation, closedTrack, bridgeUp }

/// Something that happened during one update; the UI plays sounds and shows banners for these.
sealed class RideEvent {
  const RideEvent();
}

class LeverMoved extends RideEvent {
  const LeverMoved(this.junction);

  final int junction;
}

class PassengersDelivered extends RideEvent {
  const PassengersDelivered({required this.junction, required this.car, required this.multiplier});

  final int junction;
  final int car;
  final int multiplier;
}

enum GiftKind { life, rocket, shield, slow, magnet, car }

/// A gift was picked up (a bait gift sets off [TrapSprung] instead).
class GiftTaken extends RideEvent {
  const GiftTaken(this.kind);

  final GiftKind kind;
}

/// The shield took a mistake: no life lost.
class ShieldSaved extends RideEvent {
  const ShieldSaved();
}

/// A magnet pulled the passengers of every platform of a junction into the train.
class MagnetPulled extends RideEvent {
  const MagnetPulled(this.junction);

  final int junction;
}

class TrapSprung extends RideEvent {
  const TrapSprung();
}

class RocketEnded extends RideEvent {
  const RocketEnded();
}

/// A tap on the speedometer raised the speed.
class SpeedBoosted extends RideEvent {
  const SpeedBoosted();
}

/// The extra car uncoupled.
class ExtraCarLeft extends RideEvent {
  const ExtraCarLeft();
}

class RoadworksAppeared extends RideEvent {
  const RoadworksAppeared(this.junction, {this.bridge = false});

  final int junction;

  /// A drawbridge goes up instead of a barrier.
  final bool bridge;
}

class RideLifeLost extends RideEvent {
  const RideLifeLost(this.reason);

  final RideLifeReason reason;
}

class RideBanner extends RideEvent {
  const RideBanner(this.banner);

  final GameBanner banner;
}

/// The combo multiplier went up to [multiplier].
class ComboUp extends RideEvent {
  const ComboUp(this.multiplier);

  final int multiplier;
}

/// A mistake ended a combo of [multiplier] (x2 or more).
class ComboLost extends RideEvent {
  const ComboLost(this.multiplier);

  final int multiplier;
}

/// A mistake during the tutorial: shown, but no life lost.
class TutorialMiss extends RideEvent {
  const TutorialMiss();
}

/// Things a player meets for the first time get a one-line tip.
enum RideSight { gift, bait, threeTracks, fourTracks, tunnel }

/// A sign came on screen (or the train went into a tunnel) showing these things.
class SignSeen extends RideEvent {
  const SignSeen(this.sights);

  final Set<RideSight> sights;
}

class RideGameOver extends RideEvent {
  const RideGameOver();
}

/// The game goes on with 1 life after the last one was lost (once per game).
class RideRevived extends RideEvent {
  const RideRevived();
}

/// A gift effect the game starts with (daily reward or a rewarded ad); [times] makes it last longer.
class RideBonus {
  const RideBonus(this.kind, {this.times = 1});

  final GiftKind kind;
  final int times;
}

/// Why the last life was lost, for the game over screen.
class RideLoss {
  const RideLoss(this.reason, this.station);

  final RideLifeReason reason;
  final TrainColor? station;
}
