import '/app/daily/domain/entities/daily_mission.dart';
import '/app/daily/domain/entities/mission_pick_entity.dart';
import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/ui/shared/widgets/painting/side/world.dart';

extension GameTexts on AppLocalizations {
  /// Keeps "x / goal" left to right inside Arabic and Hebrew text (an invisible left-to-right mark).
  static const String _ltr = '\u200E';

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

  /// The world behind a tunnel, on its banner.
  String worldName(World w) => switch (w) {
    World.spring => worldSpring,
    World.summer => worldSummer,
    World.desert => worldDesert,
    World.autumn => worldAutumn,
    World.winter => worldWinter,
    World.city => worldCity,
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

  String missionText(MissionPickEntity p) => switch (p.mission) {
    DailyMission.passengers => missionPassengers(p.goal),
    DailyMission.shields => missionShields(p.goal),
    DailyMission.speed => missionSpeed(p.goal),
    DailyMission.combo => missionCombo(DailyMission.comboOf(p.goal)),
    DailyMission.tunnels => missionTunnels(p.goal),
    DailyMission.gifts => missionGifts(p.goal),
    DailyMission.baits => missionBaits(p.goal),
    DailyMission.score => missionScore(p.goal),
    DailyMission.junction => missionJunction(p.goal),
    DailyMission.games => missionGames(p.goal),
    DailyMission.distance => missionDistance(p.goal),
  };

  /// Easy, medium or hard.
  String missionTier(int tier) => switch (tier) {
    0 => missionTierEasy,
    1 => missionTierMedium,
    _ => missionTierHard,
  };

  /// How far a mission is: "x / goal" (with one decimal for km, the multiplier for the combo), or "Done".
  String missionAmount(MissionProgressEntity p) {
    if (p.done) {
      return missionDone;
    }
    final double v = p.value.clamp(0, p.goal.toDouble());
    return switch (p.mission) {
      DailyMission.combo => '${_ltr}x${DailyMission.comboOf(v)} / x${DailyMission.comboOf(p.goal)}',
      DailyMission.distance => '$_ltr${v.toStringAsFixed(1)} / ${p.goal}',
      _ => '$_ltr${v.floor()} / ${p.goal}',
    };
  }
}
