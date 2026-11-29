import '/app/common/domain/game_banner.dart';
import '/app/common/domain/train_color.dart';
import '/app/endless/domain/endless_config.dart';
import '/app/ride/domain/ride_config.dart';
import '/core/gen/l10n/app_localizations.dart';

extension GameTexts on AppLocalizations {
  String colorName(TrainColor c) => switch (c) {
    TrainColor.red => colorRed,
    TrainColor.blue => colorBlue,
    TrainColor.yellow => colorYellow,
    TrainColor.green => colorGreen,
    TrainColor.purple => colorPurple,
    TrainColor.orange => colorOrange,
    TrainColor.white => colorWhite,
    TrainColor.black => colorBlack,
  };

  String bannerText(GameBanner b) => switch (b) {
    GameBanner.expressTrains => bannerExpress,
    GameBanner.freightTrains => bannerFreight,
    GameBanner.eightStations => bannerEightStations,
    GameBanner.rush => bannerRush,
    GameBanner.roadworks => bannerRoadworks,
    GameBanner.threeTracks => bannerThreeTracks,
    GameBanner.fourTracks => bannerFourTracks,
    GameBanner.rocket => bannerRocket,
    GameBanner.shield => bannerShield,
    GameBanner.slowMotion => bannerSlowMotion,
    GameBanner.magnet => bannerMagnet,
  };

  String endlessLevel(EndlessLevel l) => switch (l) {
    EndlessLevel.start => levelStart,
    EndlessLevel.expressTrains => levelExpress,
    EndlessLevel.freightTrains => levelFreight,
    EndlessLevel.eightColours => levelEightColours,
  };

  String rideLevel(RideLevel l) => switch (l) {
    RideLevel.start => levelStart,
    RideLevel.roadworks => levelRoadworks,
    RideLevel.threeTracks => levelThreeTracks,
    RideLevel.rush => levelRush,
    RideLevel.fourTracks => levelFourTracks,
  };
}
