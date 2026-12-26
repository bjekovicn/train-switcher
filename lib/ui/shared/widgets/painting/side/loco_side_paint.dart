import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/loco/classic_locos.dart';
import '/ui/shared/widgets/painting/side/loco/fast_locos.dart';
import '/ui/shared/widgets/painting/side/loco/loco_gear.dart';
import '/ui/shared/widgets/painting/side/loco/loco_pen.dart';
import '/ui/shared/widgets/painting/side/loco/steam_locos.dart';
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

/// Where the smoke of [l] comes out, seen from the rail under its middle.
Offset locoChimney(Locomotive l) {
  final Offset top = switch (l) {
    Locomotive.steam => const Offset(17, -39),
    Locomotive.gold => const Offset(12.5, -35),
    Locomotive.usa => const Offset(17.5, -36),
    Locomotive.streamliner => const Offset(9, -34),
    Locomotive.shunter => const Offset(6, -27),
    Locomotive.hauler => const Offset(-10.5, -30),
    _ => const Offset(-6.5, -32),
  };
  return Offset(_lead + top.dx * trainScale, top.dy * trainScale);
}

/// In the ride a locomotive is hardly bigger than a car (Nick, 26.12.); everywhere else it keeps its full size.
const double rideLocoScale = 0.82;

// The back end of every locomotive: it stays in its place when the locomotive is drawn smaller.
const double _back = -19.5;

/// Where [p] of a full-size locomotive is on the smaller one of the ride.
Offset onRideLoco(Offset p) => Offset(_back + (p.dx - _back) * rideLocoScale, p.dy * rideLocoScale);

/// [paintSideLoco] in the size of the ride.
void paintRideLoco(Canvas canvas, ArtPalette c, Locomotive l, {double x = 0, double bob = 0, double? ghost}) {
  final Offset origin = onRideLoco(Offset.zero);
  canvas
    ..save()
    ..translate(origin.dx, origin.dy)
    ..scale(rideLocoScale);
  // the wheels are smaller, so they turn faster over the same way
  paintSideLoco(canvas, c, l, x: x / rideLocoScale, bob: bob, ghost: ghost);
  canvas.restore();
}

/// A garage locomotive with turning wheels; (0, 0) is the rail under its middle. [x] is how far it has rolled.
/// [ghost] draws only the body, see-through (the trail of slow motion).
void paintSideLoco(Canvas canvas, ArtPalette c, Locomotive l, {double x = 0, double bob = 0, double? ghost}) {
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
  if (ghost == null && gear.front) {
    wheels();
  }
  canvas.restore();
}
