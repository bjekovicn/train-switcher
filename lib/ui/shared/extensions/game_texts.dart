import '/app/common/domain/game_banner.dart';
import '/app/common/domain/train_color.dart';
import '/app/daily/domain/daily_mission.dart';
import '/app/endless/domain/endless_config.dart';
import '/app/ride/domain/ride_config.dart';
import '/app/ride/domain/ride_event.dart';
import '/core/gen/l10n/app_localizations.dart';

extension GameTexts on AppLocalizations {
  String colorName(TrainColor c) => switch (c) {
    TrainColor.red => colorRed,
    TrainColor.blue => colorBlue,
    TrainColor.yellow => colorYellow,
    TrainColor.green => colorGreen,
    TrainColor.pink => colorPink,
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

  /// Name of a timed gift, for screen readers on its HUD timer.
  String giftName(GiftKind g) => switch (g) {
    GiftKind.life => extraLife,
    GiftKind.rocket => bannerRocket,
    GiftKind.shield => bannerShield,
    GiftKind.slow => bannerSlowMotion,
    GiftKind.magnet => bannerMagnet,
    GiftKind.car => bannerExtraCar,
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

  /// Plain name of a gift, for the daily reward, the next-game bonus and the statistics.
  String bonusName(GiftKind g) => switch (g) {
    GiftKind.life => giftNameLife,
    GiftKind.rocket => giftNameRocket,
    GiftKind.shield => giftNameShield,
    GiftKind.slow => giftNameSlow,
    GiftKind.magnet => giftNameMagnet,
    GiftKind.car => giftNameCar,
  };

  /// What a gift does, with its seconds from [cfg]: on how to play, the tutorial intro and the gift lesson.
  String giftText(GiftKind g, RideConfig cfg) => switch (g) {
    GiftKind.life => giftLife,
    GiftKind.rocket => giftRocket(cfg.rocketDuration.round()),
    GiftKind.shield => giftShield(cfg.shieldDuration.round()),
    GiftKind.slow => giftSlow(cfg.slowDuration.round()),
    GiftKind.magnet => giftMagnet(cfg.magnetDuration.round()),
    GiftKind.car => giftCar(cfg.carDuration.round()),
  };

  String missionText(DailyMission m) => switch (m) {
    DailyMission.passengers => missionPassengers(m.goal),
    DailyMission.shields => missionShields(m.goal),
    DailyMission.speed => missionSpeed(m.goal),
    DailyMission.combo => missionCombo,
    DailyMission.tunnels => missionTunnels(m.goal),
    DailyMission.gifts => missionGifts(m.goal),
    DailyMission.baits => missionBaits(m.goal),
    DailyMission.score => missionScore(m.goal),
    DailyMission.junction => missionJunction(m.goal),
    DailyMission.games => missionGames(m.goal),
    DailyMission.distance => missionDistance(m.goal),
  };
}
