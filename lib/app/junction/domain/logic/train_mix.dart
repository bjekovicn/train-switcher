import '/app/endless/domain/logic/endless_config.dart';

/// Which trains leave the tunnels of a Junction level, and how often.
abstract final class TrainMix {
  static const Map<TrainType, double> plain = {TrainType.normal: 1};
  static const Map<TrainType, double> duo = {TrainType.normal: 0.85, TrainType.duo: 0.15};
  static const Map<TrainType, double> rainbow = {TrainType.normal: 0.82, TrainType.duo: 0.14, TrainType.rainbow: 0.04};
  static const Map<TrainType, double> express = {
    TrainType.normal: 0.7,
    TrainType.fast: 0.15,
    TrainType.duo: 0.12,
    TrainType.rainbow: 0.03,
  };
  static const Map<TrainType, double> freight = {
    TrainType.normal: 0.56,
    TrainType.fast: 0.15,
    TrainType.freight: 0.14,
    TrainType.duo: 0.12,
    TrainType.rainbow: 0.03,
  };

  /// Mostly long freight trains.
  static const Map<TrainType, double> heavy = {TrainType.normal: 0.35, TrainType.freight: 0.55, TrainType.duo: 0.1};

  /// Many trains with several colours.
  static const Map<TrainType, double> party = {TrainType.normal: 0.45, TrainType.duo: 0.42, TrainType.rainbow: 0.13};
  static const Map<TrainType, double> onlyExpress = {TrainType.fast: 1};
}
