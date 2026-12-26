import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/difficulty_curve.dart';
import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/speed_curve.dart';

// Every tunable value of the ride mode lives in this file (see docs/DECISIONS.html, "Mode 2: ride").

/// Ride mode levels, shown in the level list on the pause screen.
enum RideLevel { start, threeTracks, roadworks, rush, fourTracks }

class RideStage {
  const RideStage({
    required this.at,
    required this.level,
    this.banner,
    this.palette,
    this.arms,
    this.roadworks,
    this.rush,
  });

  /// Junction number where the stage starts.
  final int at;
  final RideLevel level;
  final GameBanner? banner;

  // Everything below is inherited from the stage before when null.
  final List<TrainColor>? palette;

  /// Chance of each number of tracks (2 to 4) at a junction.
  final Map<int, double>? arms;
  final bool? roadworks;
  final bool? rush;
}

/// A stage with everything inherited filled in.
class ResolvedRideStage {
  const ResolvedRideStage({required this.palette, required this.arms, required this.roadworks, required this.rush});

  final List<TrainColor> palette;
  final Map<int, double> arms;
  final bool roadworks;
  final bool rush;
}

class RideConfig {
  const RideConfig({
    this.lives = 3,
    this.points = 10,
    this.comboEvery = 5,
    this.comboMax = 5,
    this.screenWidth = 720,
    this.trainX = 212,
    this.trackY = 222,
    this.cars = 3,
    this.carLength = 39,
    this.carSpacing = 44,
    this.armLength = 470,
    this.armOffsets = const {
      2: [-58, 74],
      3: [-76, 0, 96],
      4: [-102, -34, 38, 110],
    },
    this.curve = 155,
    this.signLead = 150,
    this.minGap = 60,
    this.barrierAt = 120,
    this.speed = const SpeedCurve(
      base: 50,
      limit: 400,
      steps: [(50, 4), (100, 3.3), (150, 2.5), (200, 1.7), (250, 1.12), (300, 0.75), (350, 0.5), (400, 0.34)],
    ),
    this.tapStep = 10,
    this.tapMax = 100,
    this.speedHeadroom = 30,
    this.scale = const SpeedScale([
      (0, 90),
      (50, 140),
      (100, 190),
      (150, 251),
      (200, 329),
      (250, 404),
      (300, 478),
      (350, 553),
      (400, 629),
    ]),
    this.gapTime = const DifficultyCurve(base: 1.6, step: -0.02, limit: 0.3),
    this.react = const DifficultyCurve(base: 1.7, step: -0.012, limit: 1.0),
    this.tapLead = 0.15,
    this.tapSpacing = 0.25,
    this.minRevealLead = 0.05,
    this.roadworksChance = 0.35,
    this.revealBefore = 1.6,
    this.closeSetArmChance = 0.65,
    this.rushEvery = 12,
    this.rushLength = 5,
    this.rushGapMul = 0.15,
    this.botDelay = 0.3,
    this.firstSplitAt = 720,
    this.stationAt = 0.5,
    this.giftsFrom = 3,
    this.doubleChance = 0.3,
    this.baitChance = 0.12,
    this.giftKinds = const {
      GiftKind.life: 0.2,
      GiftKind.rocket: 0.2,
      GiftKind.shield: 0.17,
      GiftKind.slow: 0.13,
      GiftKind.magnet: 0.13,
      GiftKind.car: 0.17,
    },
    this.fullLifePoints = 50,
    this.rocketAddKmh = 120,
    this.rocketMinKmh = 200,
    this.rocketRamp = 3.2,
    this.rocketBrake = 0.9,
    this.rocketDuration = 7,
    this.rocketMaxSpeed = 950,
    this.shieldDuration = 8,
    this.slowSpeedMul = 0.5,
    this.slowDuration = 8,
    this.magnetDuration = 7,
    this.carDuration = 14,
    this.slowMinKmh = 200,
    this.giftAt = 0.28,
    this.maxWaiting = 3,
    this.tunnelsFrom = 10,
    this.tunnelEvery = 10,
    this.tunnelExitLead = 0.15,
    this.tunnelReactMul = 0.95,
    this.tunnelSignGap = 30,
    this.tunnelMinTime = 2.5,
    this.riverChance = 0.25,
    this.drawbridgesFrom = 20,
    this.drawbridgeChance = 0.45,
    this.riverWidth = 46,
    this.drawbridgeAt = 118,
    this.stages = defaultStages,
  });

  final int lives;
  final int points;
  final int comboEvery;
  final int comboMax;

  /// Screen width in world units; where the locomotive sits on screen; the main line height.
  final double screenWidth;
  final double trainX;
  final double trackY;

  /// Passenger cars behind the locomotive.
  final int cars;
  final double carLength;
  final double carSpacing;

  /// A junction splits the line into 2–4 tracks; each passes one station, then they join again.
  final double armLength;

  /// Track offsets from the main line, top to bottom, by number of tracks.
  final Map<int, List<double>> armOffsets;
  final double curve;

  /// The sign stands this far before the split.
  final double signLead;

  /// Plain line between a join and the next sign.
  final double minGap;

  /// Distance after the split where a roadworks barrier stands.
  final double barrierAt;

  /// Speed in km/h on the speedometer: it starts at 50 and climbs per junction up to 400, ever slower the faster it is
  /// (Nick, 9.12.: every stretch 20% longer than before and no jumps in the pace; the step slides from 4 km/h per
  /// junction at 50 to 0.34 at 400, about 330 junctions to 400 after taps to 100).
  final SpeedCurve speed;

  /// Every tap on the speedometer adds [tapStep] km/h, up to [tapMax].
  final double tapStep;
  final double tapMax;

  /// Each junction is built for the speed at that moment plus [speedHeadroom] km/h, and the train never
  /// goes faster than the junction ahead was built for, so a tap never takes time away.
  final double speedHeadroom;

  /// px/s on the track for a km/h value (Nick, 9.12.): against the old straight line 78 + 0.875 × km/h it is
  /// 15% faster at 50 and 100 km/h, 20% at 150, 30% at 200 and 47% at 400 (629 px/s).
  final SpeedScale scale;

  /// Difficulty grows with the junction number.
  final DifficultyCurve gapTime;
  final DifficultyCurve react;

  /// A tap must land this long before the split.
  final double tapLead;

  /// One finger: each extra track to cycle through adds this much time.
  final double tapSpacing;
  final double minRevealLead;

  /// Roadworks: only at a junction where two tracks are right. A barrier appears late on one track:
  /// one of the right ones (the other stays open) or a wrong one. The only right track is never closed.
  final double roadworksChance;
  final double revealBefore;
  final double closeSetArmChance;

  /// Rush sections: [rushLength] junctions in a row with very little line between them.
  final int rushEvery;
  final int rushLength;
  final double rushGapMul;

  /// Seconds the autopilot waits before tapping (stays below react).
  final double botDelay;
  final double firstSplitAt;

  /// Station position along a track (0..1).
  final double stationAt;

  /// Gifts start at this junction. Sometimes two tracks are right (both colours are on board) and
  /// one of them carries a gift ([doubleChance]). Sometimes a gift waits on a wrong track as bait
  /// ([baitChance]): taking it costs a life and the gift is gone.
  final int giftsFrom;
  final double doubleChance;
  final double baitChance;

  /// How often each gift kind comes. A life with full lives gives [fullLifePoints].
  final Map<GiftKind, double> giftKinds;
  final int fullLifePoints;

  /// Rocket: the train builds up to [rocketAddKmh] km/h more, and to at least [rocketMinKmh] (Nick, 26.12.: a
  /// rocket early in a ride must still be fast), over [rocketRamp] s, and eases off in the last
  /// [rocketBrake] s (Nick, 25.12.: never straight to the top). It runs for at least [rocketDuration] s, every
  /// track is right and nothing costs a life. It ends right after a split, so the next junction
  /// gets its full time at normal speed.
  final double rocketAddKmh;
  final double rocketMinKmh;
  final double rocketRamp;
  final double rocketBrake;
  final double rocketDuration;

  /// The rocket never goes faster than this (px/s).
  final double rocketMaxSpeed;

  /// Shield: for [shieldDuration] s no mistake (wrong station, closed track, raised bridge) costs a
  /// life, then it is gone. Another shield makes it last longer.
  final double shieldDuration;

  /// Slow motion: the train runs at [slowSpeedMul] speed for [slowDuration] s (more time, never less).
  final double slowSpeedMul;
  final double slowDuration;

  /// Magnet: for [magnetDuration] s the right station also pulls in the passengers of every other
  /// platform of that junction (points for all of them). The track must still be right.
  final double magnetDuration;

  /// Extra car: a car in a colour the train lacks joins at the back for [carDuration] s, so more tracks
  /// ahead are right. It leaves when its passengers get off (once) or when its time is up.
  final double carDuration;

  /// Slow motion is only a gift at or above this speed (km/h); below it halving the speed is no help.
  final double slowMinKmh;

  /// Gift position along a track (0..1), before the station.
  final double giftAt;

  /// People waiting on each platform (1..[maxWaiting]). They board when the station is served;
  /// points = [points] × waiting × combo.
  final int maxWaiting;

  /// Tunnels: a long dark stretch of line before every [tunnelEvery]th junction from [tunnelsFrom]; behind it
  /// waits the next world (season or city). The sign is never seen before or inside a tunnel: it stands after the exit, and
  /// the entrance is far enough back that the sign is off screen when the train goes in. The exit is at least
  /// react × [tunnelReactMul] + [tapLead] + [tunnelExitLead] s before the split.
  final int tunnelsFrom;
  final int tunnelEvery;
  final double tunnelExitLead;

  /// After a tunnel the player gets this share of the usual time (5% less), never less.
  final double tunnelReactMul;

  /// The sign stands at least this far after the tunnel exit.
  final double tunnelSignGap;

  /// A tunnel is always at least this many seconds of darkness at the speed it was built for. Without it a tunnel
  /// at high speed shrank to a 40-unit stub and its darkness only flashed over the screen for a split second.
  final double tunnelMinTime;

  /// Bridges. A river sometimes crosses the plain line before a junction ([riverChance], looks
  /// only). From [drawbridgesFrom], some roadworks are a drawbridge instead ([drawbridgeChance]): a
  /// river crosses the junction [drawbridgeAt] after the split and the bridge on one track goes up.
  /// Same rules and timing as roadworks.
  final double riverChance;
  final int drawbridgesFrom;
  final double drawbridgeChance;
  final double riverWidth;
  final double drawbridgeAt;

  final List<RideStage> stages;

  /// The six most distinct colours first (Nick, 29.11.): red, yellow, white, black, blue, green.
  static const List<TrainColor> sixColours = [
    TrainColor.red,
    TrainColor.yellow,
    TrainColor.white,
    TrainColor.black,
    TrainColor.blue,
    TrainColor.green,
  ];

  static const List<TrainColor> eightColours = [
    TrainColor.red,
    TrainColor.white,
    TrainColor.yellow,
    TrainColor.pink,
    TrainColor.blue,
    TrainColor.orange,
    TrainColor.green,
    TrainColor.black,
  ];

  // Colours needed: the 4 that may be on board + one per wrong track, so 3 tracks need 6
  // colours and 4 tracks need 8.
  static const List<RideStage> defaultStages = [
    RideStage(at: 0, level: RideLevel.start, palette: sixColours, arms: {2: 1}, roadworks: false, rush: false),
    // 3 tracks come early but only now and then (about one junction in four).
    RideStage(at: 8, level: RideLevel.threeTracks, banner: GameBanner.threeTracks, arms: {2: 0.75, 3: 0.25}),
    RideStage(at: 16, level: RideLevel.roadworks, banner: GameBanner.roadworks, roadworks: true),
    RideStage(at: 30, level: RideLevel.rush, banner: GameBanner.rush, rush: true),
    RideStage(
      at: 45,
      level: RideLevel.fourTracks,
      banner: GameBanner.fourTracks,
      palette: eightColours,
      arms: {2: 0.6, 3: 0.3, 4: 0.1},
    ),
  ];

  ResolvedRideStage stageAt(int j) {
    List<TrainColor> palette = sixColours;
    Map<int, double> arms = const {2: 1};
    bool roadworks = false;
    bool rush = false;
    for (final RideStage s in stages) {
      if (s.at > j) {
        break;
      }
      palette = s.palette ?? palette;
      arms = s.arms ?? arms;
      roadworks = s.roadworks ?? roadworks;
      rush = s.rush ?? rush;
    }
    return ResolvedRideStage(palette: palette, arms: arms, roadworks: roadworks, rush: rush);
  }

  int stageIndex(int j) {
    int k = 0;
    for (int i = 0; i < stages.length; i++) {
      if (stages[i].at <= j) {
        k = i;
      }
    }
    return k;
  }

  bool inRush(int j) {
    final int first = stages.indexWhere((s) => s.rush == true);
    if (first < 0 || stages[first].at > j || !stageAt(j).rush) {
      return false;
    }
    return (j - stages[first].at) % rushEvery < rushLength;
  }
}
