import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';

enum LifeReason { wrongStation, crash }

/// Something that happened during one update; the UI plays sounds and shows banners for these.
sealed class EndlessEvent {
  const EndlessEvent();
}

class SwitchFlipped extends EndlessEvent {
  const SwitchFlipped(this.switchId);

  final String switchId;
}

/// A tap broke the ice on a frozen switch (Junction): it did not turn yet.
class IceBroken extends EndlessEvent {
  const IceBroken(this.switchId);

  final String switchId;
}

class TrainLeft extends EndlessEvent {
  const TrainLeft(this.trainId);

  final int trainId;
}

/// An express is announced: the tunnel blinks, then it leaves.
class ExpressAnnounced extends EndlessEvent {
  const ExpressAnnounced(this.trainId);

  final int trainId;
}

class TrainDelivered extends EndlessEvent {
  const TrainDelivered({required this.points, required this.multiplier, required this.station, this.gold = false});

  final int points;
  final int multiplier;

  /// The colour of the station the train reached.
  final TrainColor station;

  /// A golden train (Junction).
  final bool gold;
}

class EndlessLifeLost extends EndlessEvent {
  const EndlessLifeLost(this.reason);

  final LifeReason reason;
}

class EndlessBanner extends EndlessEvent {
  const EndlessBanner(this.banner);

  final GameBanner banner;
}

class EndlessGameOver extends EndlessEvent {
  const EndlessGameOver();
}

/// Why the last life was lost, for the game over screen.
class EndlessLoss {
  const EndlessLoss({required this.reason, required this.colorsOnTrain, required this.rainbow, this.station});

  final LifeReason reason;
  final List<TrainColor> colorsOnTrain;
  final bool rainbow;
  final TrainColor? station;
}
