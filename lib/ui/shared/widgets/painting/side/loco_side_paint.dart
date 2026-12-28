import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/loco/classic_locos.dart';
import '/ui/shared/widgets/painting/side/loco/fast_locos.dart';
import '/ui/shared/widgets/painting/side/loco/land_locos.dart';
import '/ui/shared/widgets/painting/side/loco/loco_gear.dart';
import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/loco/loco_roofs.dart';
import '/ui/shared/widgets/painting/side/loco/steam_locos.dart';
import '/ui/shared/widgets/painting/side/loco/world_locos.dart';
import '/ui/shared/widgets/painting/side/decor/snow_paint.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

// A locomotive is longer than a car: this much of it is ahead of its place on the track.
const double _lead = 7;

LocoLivery _livery(LocoColors c, Locomotive l) => switch (l) {
  Locomotive.classic => c.classic,
  Locomotive.steam => c.steam,
  Locomotive.diesel => c.diesel,
  Locomotive.electric => c.electric,
  Locomotive.soko => c.soko,
  Locomotive.night => c.night,
  Locomotive.streamliner => c.streamliner,
  Locomotive.usa => c.usa,
  Locomotive.turkey => c.turkey,
  Locomotive.swiss => c.swiss,
  Locomotive.austrian => c.austrian,
  Locomotive.german => c.german,
  Locomotive.italian => c.italian,
  Locomotive.korea => c.korea,
  Locomotive.spain => c.spain,
  Locomotive.french => c.french,
  Locomotive.bullet => c.bullet,
  Locomotive.china => c.china,
  Locomotive.maglev => c.maglev,
  Locomotive.shunter => c.shunter,
  Locomotive.hauler => c.hauler,
  Locomotive.comet => c.comet,
  Locomotive.caravan => c.caravan,
  Locomotive.plough => c.plough,
  Locomotive.petal => c.petal,
  Locomotive.aurora => c.aurora,
  Locomotive.bullet64 => c.bullet64,
  Locomotive.kyoto => c.kyoto,
  Locomotive.chrome => c.chrome,
  Locomotive.titan => c.titan,
  Locomotive.manhattan => c.manhattan,
  Locomotive.pioneer => c.pioneer,
  Locomotive.zeppelin => c.zeppelin,
  Locomotive.himalaya => c.himalaya,
  Locomotive.fjord => c.fjord,
  Locomotive.gold => c.gold,
};

/// Every locomotive has its own drawing: no two share a shape, so each is known by its silhouette (Nick, 26.12.).
void _paintBody(LocoPen pen, Locomotive l) => switch (l) {
  Locomotive.classic => pen.classicBox(),
  Locomotive.steam => pen.steamEngine(),
  Locomotive.diesel => pen.bulldogDiesel(),
  Locomotive.electric => pen.doubleElectric(),
  Locomotive.soko => pen.falcon(),
  Locomotive.night => pen.nightExpress(),
  Locomotive.streamliner => pen.streamliner(),
  Locomotive.usa => pen.giant(),
  Locomotive.turkey => pen.tiles(),
  Locomotive.swiss => pen.crocodile(),
  Locomotive.austrian => pen.alpine(),
  Locomotive.german => pen.roundExpress(),
  Locomotive.italian => pen.lounge(),
  Locomotive.korea => pen.trout(),
  Locomotive.spain => pen.duckBill(),
  Locomotive.french => pen.doubleDecker(),
  Locomotive.bullet => pen.needleNose(),
  Locomotive.china => pen.dragon(),
  Locomotive.maglev => pen.floating(),
  Locomotive.shunter => pen.gecko(),
  Locomotive.hauler => pen.freightHauler(),
  Locomotive.comet => pen.rocketComet(),
  Locomotive.caravan => pen.desertCaravan(),
  Locomotive.plough => pen.snowPlough(),
  Locomotive.petal => pen.blossomTram(),
  Locomotive.aurora => pen.northernLights(),
  Locomotive.bullet64 => pen.firstBullet(),
  Locomotive.kyoto => pen.lacquerCruiser(),
  Locomotive.chrome => pen.chromeStreak(),
  Locomotive.titan => pen.steelTitan(),
  Locomotive.manhattan => pen.decoExpress(),
  Locomotive.pioneer => pen.pioneer(),
  Locomotive.zeppelin => pen.propellerZeppelin(),
  Locomotive.himalaya => pen.mountainClimber(),
  Locomotive.fjord => pen.fjordGiant(),
  Locomotive.gold => pen.royal(),
};

// Half the width of the picture and its height over the rail, with room for the outline.
const double _half = 38;
const double _top = 43;

/// Sharper than the scenery: the garage shows one locomotive big.
const double _resolution = 4;

Sprite _locoBody(ArtPalette c, Locomotive l) =>
    SpriteCache.shared.get(('loco', l), _half * 2, _top + 3, resolution: _resolution, (canvas, _) {
      canvas.translate(_half, _top);
      _paintBody(LocoPen(canvas, c, _livery(c.loco, l)), l);
    });

/// The snow on the roofs of [l], laid over its body in winter.
Sprite locoSnow(ArtPalette c, Locomotive l) =>
    SpriteCache.shared.get(('loco snow', l), _half * 2, _top + 3, resolution: _resolution, (canvas, _) {
      canvas.translate(_half, _top);
      for (final RoofLine roof in locoRoofs(l)) {
        paintRoofSnow(canvas, c, roof);
      }
    });

/// Where the smoke of [l] comes out, seen from the rail under its middle.
Offset locoChimney(Locomotive l) {
  final Offset top = switch (l) {
    Locomotive.steam => const Offset(17, -39),
    Locomotive.gold => const Offset(12.5, -35),
    Locomotive.usa => const Offset(17.5, -36),
    Locomotive.streamliner => const Offset(9, -34),
    Locomotive.shunter => const Offset(6, -27),
    Locomotive.hauler => const Offset(-10.5, -30),
    Locomotive.caravan => const Offset(18, -39),
    Locomotive.plough => const Offset(-24, -32),
    Locomotive.titan => const Offset(5, -37),
    Locomotive.manhattan => const Offset(8, -32),
    Locomotive.pioneer => const Offset(22.8, -41),
    Locomotive.himalaya => const Offset(18, -40),
    Locomotive.fjord => const Offset(17.3, -40),
    _ => const Offset(-6.5, -32),
  };
  return Offset(_lead + top.dx * trainScale, top.dy * trainScale);
}

/// In front of its train (the ride and home) a locomotive is hardly bigger than a car (Nick, 26.12.); in the garage and
/// on the small pictures it keeps its full size.
const double trainLocoScale = 0.82;

// The back end of every locomotive: it stays in its place when the locomotive is drawn smaller.
const double _back = -19.5;

/// Where [p] of a full-size locomotive is on the smaller one of a train.
Offset onTrainLoco(Offset p) => Offset(_back + (p.dx - _back) * trainLocoScale, p.dy * trainLocoScale);

/// [paintSideLoco] in the size it has in front of its train.
void paintTrainLoco(
  Canvas canvas,
  ArtPalette c,
  Locomotive l, {
  double x = 0,
  double bob = 0,
  double? ghost,
  bool snow = false,
}) {
  final Offset origin = onTrainLoco(Offset.zero);
  canvas
    ..save()
    ..translate(origin.dx, origin.dy)
    ..scale(trainLocoScale);
  // the wheels are smaller, so they turn faster over the same way
  paintSideLoco(canvas, c, l, x: x / trainLocoScale, bob: bob, ghost: ghost, snow: snow);
  canvas.restore();
}

/// How far the headlight of [paintTrainLoco] is from its place on a full-size locomotive.
Offset get trainLampShift {
  const Offset lamp = Offset(27, -19);
  return onTrainLoco(lamp) - lamp;
}

/// A garage locomotive with turning wheels; (0, 0) is the rail under its middle. [x] is how far it has rolled.
/// [ghost] draws only the body, see-through (the trail of slow motion). [snow] lies on its roofs.
void paintSideLoco(
  Canvas canvas,
  ArtPalette c,
  Locomotive l, {
  double x = 0,
  double bob = 0,
  double? ghost,
  bool snow = false,
}) {
  final LocoGear gear = LocoGear.of(l);
  void wheels() => gear.paint(canvas, c, x, _livery(c.loco, l).wheel);
  // moved forward, so its back end stands as far from the first car as the cars from each other
  canvas
    ..save()
    ..translate(_lead, 0)
    ..scale(trainScale);
  if (ghost == null && !gear.front) {
    wheels();
  }
  _locoBody(c, l).paint(canvas, -_half, -_top + bob, alpha: ghost ?? 1, colors: c);
  if (snow) {
    locoSnow(c, l).paint(canvas, -_half, -_top + bob, alpha: ghost ?? 1, colors: c);
  }
  if (ghost == null && gear.front) {
    wheels();
  }
  canvas.restore();
}
