import '/app/railway/domain/entities/game_banner.dart';
import '/app/railway/domain/entities/train_color.dart';
import '/app/railway/domain/logic/difficulty_curve.dart';

// Every tunable value of the endless mode lives in this file (same values as the approved
// prototype, see docs/DECISIONS.html).

enum TrainType { normal, fast, freight, duo, rainbow }

enum NodeType { tunnel, switchNode, merge, station }

/// Endless mode levels, shown in the level list on the pause screen.
enum EndlessLevel { start, expressTrains, freightTrains, eightColours }

class TrainTypeConfig {
  const TrainTypeConfig({
    required this.cars,
    required this.speedMul,
    required this.points,
    this.colors = 1,
    this.announce = 0,
    this.quietBefore = 0,
    this.exclusive = false,
  });

  final int cars;
  final double speedMul;
  final int points;

  /// How many station colours the train may go to; 0 = any station (rainbow).
  final int colors;

  /// Express: seconds the tunnel blinks before the train leaves.
  final double announce;

  /// Express: seconds without a new train before it is announced.
  final double quietBefore;

  /// Express: while it is on the track no other train leaves.
  final bool exclusive;
}

class PlannerConfig {
  const PlannerConfig({
    this.marginPx = 34,
    this.unlockReact = 0.3,
    this.tapLead = 0.1,
    this.tapSpacing = 0.3,
    this.repickAfter = 2.0,
    this.repickTries = 1,
  });

  /// Minimum free distance between two trains at any shared point.
  final double marginPx;

  /// Seconds after a switch is freed before the player is expected to tap it.
  final double unlockReact;

  /// A tap must land at least this long before the train reaches the switch.
  final double tapLead;

  /// One finger: minimum time between two required taps.
  final double tapSpacing;

  /// If the waiting train still cannot leave fairly, pick a different one.
  final double repickAfter;

  /// How many different trains are tried then; 1 waits again with the first one.
  final int repickTries;
}

class CarConfig {
  const CarConfig({this.length = 18, this.spacing = 22, this.width = 14, this.collisionDist = 14});

  final double length;
  final double spacing;
  final double width;
  final double collisionDist;
}

/// Right after a big change (8 stations) the game starts slower, then catches up over [over] trains.
class StageEase {
  const StageEase({required this.speedMul, required this.gapMul, required this.reactMul, required this.over});

  final double speedMul;
  final double gapMul;
  final double reactMul;
  final int over;
}

class EndlessStage {
  const EndlessStage({
    required this.at,
    required this.level,
    required this.map,
    required this.types,
    this.banner,
    this.ease,
  });

  /// Delivered trains needed to reach this stage.
  final int at;
  final EndlessLevel level;
  final String map;
  final Map<TrainType, double> types;
  final GameBanner? banner;
  final StageEase? ease;
}

class RushConfig {
  const RushConfig({
    this.firstAt = 8,
    this.every = 14,
    this.trains = 5,
    this.doubleFrom = 30,
    this.doubleChance = 0.4,
    this.fade = 1.0,
  });

  final int firstAt;
  final int every;
  final int trains;
  final int doubleFrom;
  final double doubleChance;
  final double fade;
}

class NodeDef {
  const NodeDef(this.id, this.type, this.x, this.y, {this.color, this.rush = false});

  final String id;
  final NodeType type;
  final double x;
  final double y;
  final TrainColor? color;

  /// Rush tunnel: on the map all the time, but sends trains only during a rush.
  final bool rush;
}

class MapDef {
  const MapDef({required this.nodes, required this.edges, this.stationScale = 1});

  final List<NodeDef> nodes;
  final List<(String, String)> edges;
  final double stationScale;
}

class EndlessConfig {
  const EndlessConfig({
    this.lives = 3,
    this.speed = const DifficultyCurve(base: 62, step: 0.55, limit: 125),
    this.spawnGap = const DifficultyCurve(base: 3.4, step: -0.022, limit: 1.15),
    this.react = const DifficultyCurve(base: 1.2, step: -0.005, limit: 0.65),
    this.planner = const PlannerConfig(),
    this.trainTypes = defaultTrainTypes,
    this.car = const CarConfig(),
    this.comboEvery = 5,
    this.comboMax = 5,
    this.morphTime = 1.4,
    this.firstSpawnDelay = 1.5,
    this.stages = defaultStages,
    this.rush = const RushConfig(),
    this.maps = defaultMaps,
    this.goldChance = 0,
    this.goldSpeedMul = 1.25,
  });

  final int lives;

  /// Difficulty grows with the number of delivered trains.
  final DifficultyCurve speed;
  final DifficultyCurve spawnGap;
  final DifficultyCurve react;
  final PlannerConfig planner;
  final Map<TrainType, TrainTypeConfig> trainTypes;
  final CarConfig car;
  final int comboEvery;
  final int comboMax;
  final double morphTime;
  final double firstSpawnDelay;
  final List<EndlessStage> stages;
  final RushConfig rush;
  final Map<String, MapDef> maps;

  /// Junction: how often a normal train is a golden one, and how much faster it is.
  final double goldChance;
  final double goldSpeedMul;

  static const Map<TrainType, TrainTypeConfig> defaultTrainTypes = {
    TrainType.normal: TrainTypeConfig(cars: 3, speedMul: 1.0, points: 10),
    TrainType.fast: TrainTypeConfig(
      cars: 2,
      speedMul: 1.55,
      points: 15,
      announce: 1.8,
      quietBefore: 2.0,
      exclusive: true,
    ),
    TrainType.freight: TrainTypeConfig(cars: 6, speedMul: 0.7, points: 20),
    TrainType.duo: TrainTypeConfig(cars: 4, speedMul: 1.0, points: 15, colors: 2),
    TrainType.rainbow: TrainTypeConfig(cars: 5, speedMul: 1.0, points: 25, colors: 0),
  };

  static const List<EndlessStage> defaultStages = [
    EndlessStage(
      at: 0,
      level: EndlessLevel.start,
      map: 'Y',
      types: {TrainType.normal: 0.85, TrainType.duo: 0.12, TrainType.rainbow: 0.03},
    ),
    EndlessStage(
      at: 10,
      level: EndlessLevel.expressTrains,
      map: 'Y',
      types: {TrainType.normal: 0.68, TrainType.fast: 0.17, TrainType.duo: 0.12, TrainType.rainbow: 0.03},
      banner: GameBanner.expressTrains,
    ),
    EndlessStage(
      at: 20,
      level: EndlessLevel.freightTrains,
      map: 'Y',
      types: {
        TrainType.normal: 0.56,
        TrainType.fast: 0.15,
        TrainType.freight: 0.14,
        TrainType.duo: 0.12,
        TrainType.rainbow: 0.03,
      },
      banner: GameBanner.freightTrains,
    ),
    EndlessStage(
      at: 35,
      level: EndlessLevel.eightColours,
      map: 'Y8',
      types: {
        TrainType.normal: 0.56,
        TrainType.fast: 0.15,
        TrainType.freight: 0.14,
        TrainType.duo: 0.12,
        TrainType.rainbow: 0.03,
      },
      banner: GameBanner.eightStations,
      ease: StageEase(speedMul: 0.65, gapMul: 1.6, reactMul: 1.3, over: 20),
    ),
  ];

  // One main tunnel on the left; every station is the same number of switches away (binary tree).
  // Rush tunnels sit above and below and join the main line BEFORE the first switch.
  static const Map<String, MapDef> defaultMaps = {
    'Y': MapDef(
      nodes: [
        NodeDef('T1', NodeType.tunnel, 50, 225),
        NodeDef('T2', NodeType.tunnel, 50, 135, rush: true),
        NodeDef('T3', NodeType.tunnel, 50, 315, rush: true),
        NodeDef('M', NodeType.merge, 185, 225),
        NodeDef('S1', NodeType.switchNode, 270, 225),
        NodeDef('S2', NodeType.switchNode, 440, 150),
        NodeDef('S3', NodeType.switchNode, 440, 300),
        NodeDef('R', NodeType.station, 615, 112, color: TrainColor.red),
        NodeDef('Y', NodeType.station, 615, 188, color: TrainColor.yellow),
        NodeDef('B', NodeType.station, 615, 262, color: TrainColor.blue),
        NodeDef('G', NodeType.station, 615, 338, color: TrainColor.green),
      ],
      edges: [
        ('T1', 'M'),
        ('T2', 'M'),
        ('T3', 'M'),
        ('M', 'S1'),
        ('S1', 'S2'),
        ('S1', 'S3'),
        ('S2', 'R'),
        ('S2', 'Y'),
        ('S3', 'B'),
        ('S3', 'G'),
      ],
    ),
    // 8 stations on a gentle arc (a tree crown), 3 switches to each.
    'Y8': MapDef(
      stationScale: 0.74,
      nodes: [
        NodeDef('T1', NodeType.tunnel, 50, 225),
        NodeDef('T2', NodeType.tunnel, 50, 135, rush: true),
        NodeDef('T3', NodeType.tunnel, 50, 315, rush: true),
        NodeDef('M', NodeType.merge, 135, 225),
        NodeDef('S1', NodeType.switchNode, 205, 225),
        NodeDef('S2', NodeType.switchNode, 305, 143),
        NodeDef('S3', NodeType.switchNode, 305, 307),
        NodeDef('Q1', NodeType.switchNode, 410, 102),
        NodeDef('Q2', NodeType.switchNode, 410, 184),
        NodeDef('Q3', NodeType.switchNode, 410, 266),
        NodeDef('Q4', NodeType.switchNode, 410, 348),
        NodeDef('R', NodeType.station, 546, 81.5, color: TrainColor.red),
        NodeDef('W', NodeType.station, 612, 122.5, color: TrainColor.white),
        NodeDef('Y', NodeType.station, 639, 163.5, color: TrainColor.yellow),
        NodeDef('P', NodeType.station, 651, 204.5, color: TrainColor.pink),
        NodeDef('B', NodeType.station, 651, 245.5, color: TrainColor.blue),
        NodeDef('O', NodeType.station, 639, 286.5, color: TrainColor.orange),
        NodeDef('G', NodeType.station, 612, 327.5, color: TrainColor.green),
        NodeDef('K', NodeType.station, 546, 368.5, color: TrainColor.black),
      ],
      edges: [
        ('T1', 'M'),
        ('T2', 'M'),
        ('T3', 'M'),
        ('M', 'S1'),
        ('S1', 'S2'),
        ('S1', 'S3'),
        ('S2', 'Q1'),
        ('S2', 'Q2'),
        ('S3', 'Q3'),
        ('S3', 'Q4'),
        ('Q1', 'R'),
        ('Q1', 'W'),
        ('Q2', 'Y'),
        ('Q2', 'P'),
        ('Q3', 'B'),
        ('Q3', 'O'),
        ('Q4', 'G'),
        ('Q4', 'K'),
      ],
    ),
  };
}
