import '/app/endless/domain/logic/endless_config.dart';
import '/app/railway/domain/entities/train_color.dart';

/// The track maps of the Junction levels (Nick 28.12.: more varied levels). 'Y' and 'Y8' come from the endless mode.
/// Every tunnel has exactly one way to each station it reaches, tracks never cross, and stations are far enough apart
/// for two trains side by side, so the planner's guarantees hold on all of them.
abstract final class JunctionMaps {
  static const Map<String, MapDef> all = {
    ...EndlessConfig.defaultMaps,
    'Y3': _three,
    'Y5': _five,
    'Y6': _six,
    'L5': _line5,
    'L6': _line6,
    'D4': _double4,
    'D6': _double6,
    'D8': _double8,
    'J5': _joined,
  };

  /// Maps with the two side tunnels (for rush sessions and the three tunnels twist).
  static const Set<String> withSideTunnels = {'Y3', 'Y', 'Y5', 'Y6', 'L5', 'L6', 'Y8'};

  /// Maps with enough way before the first switch for express trains alone: elsewhere they could not leave fairly.
  static const Set<String> forExpress = {'Y', 'Y5', 'Y6', 'D4', 'D6', 'D8', 'Y8'};

  /// Maps where there is a lot to watch: a level on them starts a bit slower.
  static const Set<String> busy = {'Y8', 'D8', 'L6', 'Y6', 'D6'};

  /// The colours of the stations of [map].
  static List<TrainColor> colors(String map) => [
    for (final NodeDef n in all[map]!.nodes)
      if (n.type == NodeType.station) n.color!,
  ];

  // The main tunnel in the middle and the two side tunnels, joining before the first switch.
  static const List<NodeDef> _tunnels = [
    NodeDef('T1', NodeType.tunnel, 50, 225),
    NodeDef('T2', NodeType.tunnel, 50, 135, rush: true),
    NodeDef('T3', NodeType.tunnel, 50, 315, rush: true),
  ];
  static const List<(String, String)> _join = [('T1', 'M'), ('T2', 'M'), ('T3', 'M'), ('M', 'S1')];

  static const MapDef _three = MapDef(
    nodes: [
      ..._tunnels,
      NodeDef('M', NodeType.merge, 185, 225),
      NodeDef('S1', NodeType.switchNode, 280, 225),
      NodeDef('S2', NodeType.switchNode, 440, 278),
      NodeDef('R', NodeType.station, 615, 135, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 615, 232, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 615, 329, color: TrainColor.blue),
    ],
    edges: [..._join, ('S1', 'R'), ('S1', 'S2'), ('S2', 'Y'), ('S2', 'B')],
  );

  static const MapDef _five = MapDef(
    stationScale: 0.88,
    nodes: [
      ..._tunnels,
      NodeDef('M', NodeType.merge, 150, 225),
      NodeDef('S1', NodeType.switchNode, 230, 225),
      NodeDef('S2', NodeType.switchNode, 400, 138),
      NodeDef('S3', NodeType.switchNode, 370, 290),
      NodeDef('S4', NodeType.switchNode, 490, 325),
      NodeDef('R', NodeType.station, 625, 104, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 625, 168, color: TrainColor.yellow),
      NodeDef('O', NodeType.station, 625, 232, color: TrainColor.orange),
      NodeDef('B', NodeType.station, 625, 296, color: TrainColor.blue),
      NodeDef('G', NodeType.station, 625, 360, color: TrainColor.green),
    ],
    edges: [
      ..._join,
      ('S1', 'S2'),
      ('S1', 'S3'),
      ('S2', 'R'),
      ('S2', 'Y'),
      ('S3', 'O'),
      ('S3', 'S4'),
      ('S4', 'B'),
      ('S4', 'G'),
    ],
  );

  static const MapDef _six = MapDef(
    stationScale: 0.76,
    nodes: [
      ..._tunnels,
      NodeDef('M', NodeType.merge, 135, 225),
      NodeDef('S1', NodeType.switchNode, 210, 225),
      NodeDef('S2', NodeType.switchNode, 320, 140),
      NodeDef('S3', NodeType.switchNode, 320, 310),
      NodeDef('Q1', NodeType.switchNode, 450, 172),
      NodeDef('Q2', NodeType.switchNode, 450, 278),
      NodeDef('R', NodeType.station, 625, 90, color: TrainColor.red),
      NodeDef('W', NodeType.station, 645, 144, color: TrainColor.white),
      NodeDef('Y', NodeType.station, 645, 198, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 645, 252, color: TrainColor.blue),
      NodeDef('O', NodeType.station, 645, 306, color: TrainColor.orange),
      NodeDef('G', NodeType.station, 625, 360, color: TrainColor.green),
    ],
    edges: [
      ..._join,
      ('S1', 'S2'),
      ('S1', 'S3'),
      ('S2', 'R'),
      ('S2', 'Q1'),
      ('Q1', 'W'),
      ('Q1', 'Y'),
      ('S3', 'Q2'),
      ('S3', 'G'),
      ('Q2', 'B'),
      ('Q2', 'O'),
    ],
  );

  // One long line with a station up, a station down ...
  static const MapDef _line5 = MapDef(
    stationScale: 0.88,
    nodes: [
      ..._tunnels,
      NodeDef('M', NodeType.merge, 125, 225),
      NodeDef('S1', NodeType.switchNode, 195, 225),
      NodeDef('S2', NodeType.switchNode, 305, 225),
      NodeDef('S3', NodeType.switchNode, 415, 225),
      NodeDef('S4', NodeType.switchNode, 525, 225),
      NodeDef('R', NodeType.station, 345, 118, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 460, 338, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 565, 118, color: TrainColor.blue),
      NodeDef('O', NodeType.station, 650, 185, color: TrainColor.orange),
      NodeDef('G', NodeType.station, 650, 282, color: TrainColor.green),
    ],
    edges: [
      ..._join,
      ('S1', 'R'),
      ('S1', 'S2'),
      ('S2', 'S3'),
      ('S2', 'Y'),
      ('S3', 'B'),
      ('S3', 'S4'),
      ('S4', 'O'),
      ('S4', 'G'),
    ],
  );

  static const MapDef _line6 = MapDef(
    stationScale: 0.76,
    nodes: [
      ..._tunnels,
      NodeDef('M', NodeType.merge, 115, 225),
      NodeDef('S1', NodeType.switchNode, 175, 225),
      NodeDef('S2', NodeType.switchNode, 270, 225),
      NodeDef('S3', NodeType.switchNode, 365, 225),
      NodeDef('S4', NodeType.switchNode, 460, 225),
      NodeDef('S5', NodeType.switchNode, 555, 225),
      NodeDef('R', NodeType.station, 310, 112, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 410, 338, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 500, 112, color: TrainColor.blue),
      NodeDef('O', NodeType.station, 600, 338, color: TrainColor.orange),
      NodeDef('G', NodeType.station, 660, 180, color: TrainColor.green),
      NodeDef('P', NodeType.station, 660, 270, color: TrainColor.pink),
    ],
    edges: [
      ..._join,
      ('S1', 'R'),
      ('S1', 'S2'),
      ('S2', 'S3'),
      ('S2', 'Y'),
      ('S3', 'B'),
      ('S3', 'S4'),
      ('S4', 'S5'),
      ('S4', 'O'),
      ('S5', 'G'),
      ('S5', 'P'),
    ],
  );

  // Two lines side by side, each with its own tunnel and its own stations.
  static const MapDef _double4 = MapDef(
    nodes: [
      NodeDef('T1', NodeType.tunnel, 50, 145),
      NodeDef('T2', NodeType.tunnel, 50, 305),
      NodeDef('S1', NodeType.switchNode, 350, 145),
      NodeDef('S2', NodeType.switchNode, 350, 305),
      NodeDef('R', NodeType.station, 615, 108, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 615, 186, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 615, 264, color: TrainColor.blue),
      NodeDef('G', NodeType.station, 615, 342, color: TrainColor.green),
    ],
    edges: [('T1', 'S1'), ('T2', 'S2'), ('S1', 'R'), ('S1', 'Y'), ('S2', 'B'), ('S2', 'G')],
  );

  static const MapDef _double6 = MapDef(
    stationScale: 0.76,
    nodes: [
      NodeDef('T1', NodeType.tunnel, 50, 135),
      NodeDef('T2', NodeType.tunnel, 50, 315),
      NodeDef('S1', NodeType.switchNode, 250, 135),
      NodeDef('S2', NodeType.switchNode, 430, 172),
      NodeDef('S3', NodeType.switchNode, 250, 315),
      NodeDef('S4', NodeType.switchNode, 430, 278),
      NodeDef('R', NodeType.station, 625, 90, color: TrainColor.red),
      NodeDef('W', NodeType.station, 645, 144, color: TrainColor.white),
      NodeDef('Y', NodeType.station, 645, 198, color: TrainColor.yellow),
      NodeDef('B', NodeType.station, 645, 252, color: TrainColor.blue),
      NodeDef('O', NodeType.station, 645, 306, color: TrainColor.orange),
      NodeDef('G', NodeType.station, 625, 360, color: TrainColor.green),
    ],
    edges: [
      ('T1', 'S1'),
      ('S1', 'R'),
      ('S1', 'S2'),
      ('S2', 'W'),
      ('S2', 'Y'),
      ('T2', 'S3'),
      ('S3', 'S4'),
      ('S3', 'G'),
      ('S4', 'B'),
      ('S4', 'O'),
    ],
  );

  static const MapDef _double8 = MapDef(
    stationScale: 0.7,
    nodes: [
      NodeDef('T1', NodeType.tunnel, 50, 143),
      NodeDef('T2', NodeType.tunnel, 50, 307),
      NodeDef('S1', NodeType.switchNode, 210, 143),
      NodeDef('S2', NodeType.switchNode, 370, 102),
      NodeDef('S3', NodeType.switchNode, 370, 184),
      NodeDef('S4', NodeType.switchNode, 210, 307),
      NodeDef('S5', NodeType.switchNode, 370, 266),
      NodeDef('S6', NodeType.switchNode, 370, 348),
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
      ('T1', 'S1'),
      ('S1', 'S2'),
      ('S1', 'S3'),
      ('S2', 'R'),
      ('S2', 'W'),
      ('S3', 'Y'),
      ('S3', 'P'),
      ('T2', 'S4'),
      ('S4', 'S5'),
      ('S4', 'S6'),
      ('S5', 'B'),
      ('S5', 'O'),
      ('S6', 'G'),
      ('S6', 'K'),
    ],
  );

  // Two tunnels: trains of the lower one join the line of the upper one, and reach only the lower stations.
  static const MapDef _joined = MapDef(
    stationScale: 0.88,
    nodes: [
      NodeDef('T1', NodeType.tunnel, 50, 145),
      NodeDef('T2', NodeType.tunnel, 50, 320),
      NodeDef('S1', NodeType.switchNode, 195, 145),
      NodeDef('S2', NodeType.switchNode, 410, 132),
      NodeDef('M', NodeType.merge, 330, 290),
      NodeDef('S3', NodeType.switchNode, 400, 290),
      NodeDef('S4', NodeType.switchNode, 500, 325),
      NodeDef('R', NodeType.station, 625, 104, color: TrainColor.red),
      NodeDef('Y', NodeType.station, 625, 168, color: TrainColor.yellow),
      NodeDef('O', NodeType.station, 625, 232, color: TrainColor.orange),
      NodeDef('B', NodeType.station, 625, 296, color: TrainColor.blue),
      NodeDef('G', NodeType.station, 625, 360, color: TrainColor.green),
    ],
    edges: [
      ('T1', 'S1'),
      ('S1', 'S2'),
      ('S1', 'M'),
      ('T2', 'M'),
      ('M', 'S3'),
      ('S2', 'R'),
      ('S2', 'Y'),
      ('S3', 'O'),
      ('S3', 'S4'),
      ('S4', 'B'),
      ('S4', 'G'),
    ],
  );
}
