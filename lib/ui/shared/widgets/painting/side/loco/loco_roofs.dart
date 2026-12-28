import '/app/garage/domain/entities/locomotive.dart';
import '/ui/shared/widgets/painting/side/decor/snow_paint.dart';

/// Where snow lies on [l]: its roofs, seen from the rail under its middle. Never on a chimney, a lamp or a windscreen.
List<RoofLine> locoRoofs(Locomotive l) => switch (l) {
  Locomotive.classic => const [
    [(-26, -29.5), (-20, -32), (-16, -34), (-9, -34), (-5, -32), (16, -32), (22, -30.5)],
  ],
  Locomotive.steam => const [
    [(-28, -32.4), (-23, -34.5), (-18, -35), (-12.5, -34.4), (-7.5, -32.4)],
  ],
  Locomotive.diesel => const [
    [(-26.5, -29.5), (-21, -30), (-20, -32.2), (7, -32.2), (8, -29.5), (11.5, -29.2)],
    [(19.5, -21.3), (23, -20.9), (26, -19.7)],
  ],
  Locomotive.electric => const [
    [(-20, -28.5), (-7.5, -28.5), (-4, -31.5), (5, -31.5), (8.5, -28.5), (20.5, -28.5)],
  ],
  Locomotive.soko => const [
    [(-26.5, -28.5), (6, -28.5), (11, -28)],
  ],
  Locomotive.night => const [
    [(-25.5, -28), (-22.5, -31.8), (-17, -33), (11, -33), (17, -31.4)],
  ],
  Locomotive.streamliner => const [
    [(-26.5, -31.2), (-20, -32.7), (-10, -32), (3.5, -31.7)],
  ],
  Locomotive.usa => const [
    [(-30, -37.5), (-10, -37.5)],
    [(-7, -34.5), (0, -34.5)],
    [(3, -34.5), (10, -34.5)],
  ],
  Locomotive.turkey => const [
    [(-26.5, -29), (7, -29), (13, -28.1)],
  ],
  Locomotive.swiss => const [
    [(-28, -17.4), (-24, -20.5), (-13.5, -22.8)],
    [(15, -22.4), (24, -20.5), (28, -17.4)],
    [(-13, -34), (15, -34)],
  ],
  Locomotive.austrian => const [
    [(-26.5, -27.5), (-23.5, -30.5), (-18, -31.5), (8, -31.5), (14, -30.4)],
  ],
  Locomotive.german => const [
    [(-22, -27), (-18, -29.7), (-13, -30.5), (-3, -30.5), (0, -33), (14, -33), (19, -29)],
  ],
  Locomotive.italian => const [
    [(-26.5, -28), (0, -28)],
    [(3, -32.3), (4.3, -34.1), (7, -35.8), (11, -36.5), (15, -35.4)],
  ],
  Locomotive.korea => const [
    [(-26.5, -28), (3, -28), (9, -27.2)],
  ],
  Locomotive.spain => const [
    [(-26.5, -29), (-6, -29), (1, -28)],
  ],
  Locomotive.french => const [
    [(-26.5, -35), (8, -35), (12, -34)],
  ],
  Locomotive.bullet => const [
    [(-26.5, -28), (-7, -28), (-1, -29.9), (4, -30.5), (7, -29.6)],
  ],
  Locomotive.china => const [
    [(-26.5, -28.5), (4, -28.5), (10, -27.7)],
  ],
  Locomotive.maglev => const [
    [(-26.5, -25), (-24, -26), (-13, -26), (-8, -25)],
  ],
  Locomotive.shunter => const [
    [(-28.5, -34.5), (-3.5, -34.5)],
    [(9.5, -22), (18, -22)],
  ],
  Locomotive.hauler => const [
    [(-27, -27), (-24, -27), (-23, -30.5), (-16, -30.5)],
    [(-4.5, -36), (15.5, -36)],
  ],
  Locomotive.comet => const [
    [(-9, -28), (0, -28), (7, -27.4)],
    [(-29, -39), (-22, -38), (-15.5, -32.4)],
  ],
  Locomotive.caravan => const [
    [(-28.6, -37), (-8.4, -37)],
    [(-4, -32.6), (1.5, -35), (6.6, -32.6)],
  ],
  Locomotive.plough => const [
    [(-26.5, -32), (-18.6, -32)],
    [(-10.4, -32), (2, -32)],
  ],
  Locomotive.petal => const [
    [(-21, -33.8), (-19.6, -35), (14.6, -35), (16, -33.8)],
  ],
  Locomotive.aurora => const [
    [(-19, -32.6), (-14, -34), (0, -34), (5, -32.6)],
  ],
  Locomotive.bullet64 => const [
    [(-26.5, -29), (5, -29), (10, -28.2)],
  ],
  Locomotive.kyoto => const [
    [(-26, -31.5), (-21, -32), (-20, -34.5), (6, -34.5), (7, -32), (20, -32), (24.5, -30.8)],
  ],
  Locomotive.chrome => const [
    [(-26.5, -30), (9, -30), (13, -29.2)],
  ],
  Locomotive.titan => const [
    [(-27.5, -32), (-25.6, -33), (-3.5, -33)],
  ],
  Locomotive.manhattan => const [
    [(-29.5, -35.4), (-10.5, -35.4)],
    [(-6, -30.6), (4, -30.6)],
  ],
  Locomotive.pioneer => const [
    [(-27, -20), (-24, -22), (-18, -22), (-15, -20)],
    [(8.5, -26), (19, -26)],
  ],
  Locomotive.zeppelin => const [
    [(-19.5, -37.2), (-15, -38.4), (-8, -37.7), (-4, -36.2)],
    [(-2, -27), (10, -27), (17, -25.8)],
  ],
  Locomotive.himalaya => const [
    [(-28, -31.6), (-23, -33.9), (-17.5, -34.6), (-12, -33.9), (-7, -31.6)],
    [(-4, -30), (2.5, -30)],
  ],
  Locomotive.fjord => const [
    [(-30, -36), (-9.4, -36)],
  ],
  Locomotive.gold => const [
    [(-29.5, -35.4), (-9.5, -35.4)],
    [(-5.5, -31), (7, -31)],
  ],
};
