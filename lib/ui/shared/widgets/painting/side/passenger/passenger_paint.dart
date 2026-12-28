import 'dart:math' as math;
import 'dart:ui';

import '/app/railway/domain/entities/train_color.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/passenger/city_clothes.dart';
import '/ui/shared/widgets/painting/side/passenger/clothes_pen.dart';
import '/ui/shared/widgets/painting/side/passenger/gulf_clothes.dart';
import '/ui/shared/widgets/painting/side/passenger/luggage_paint.dart';
import '/ui/shared/widgets/painting/side/passenger/passenger_look.dart';
import '/ui/shared/widgets/painting/side/passenger/rain_clothes.dart';
import '/ui/shared/widgets/painting/side/passenger/sun_clothes.dart';
import '/ui/shared/widgets/painting/side/passenger/winter_clothes.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';
import '/ui/shared/widgets/painting/side/world.dart';

const double _half = 8.5;
const double _top = 27;

/// A dressed passenger without the eyes and without what it carries.
Sprite dressedPassenger(ArtPalette c, TrainColor color, PassengerLook look) => SpriteCache.shared.get(
  (look.world, 'passenger', (color, look.kind, look.santa)),
  _half * 2,
  _top + 2,
  resolution: 4.5,
  (canvas, _) {
    canvas.translate(_half, _top);
    _dress(ClothesPen(canvas, c, color), look);
  },
);

void _dress(ClothesPen pen, PassengerLook look) {
  final double lift = look.lift;
  switch (look.world) {
    case World.spring || World.summer:
      pen.plainBody();
    case World.desert:
      look.gulf ? pen.whiteRobe(lift, cloak: look.kind == 3) : pen.robe(lift);
    case World.autumn:
      pen.raincoat(lift);
    case World.winter:
      pen.winterCoat(lift);
    case World.city:
      pen.suit(lift);
  }
  if (look.umbrella) {
    pen.umbrella();
  }
  if (look.cane) {
    pen.cane();
  }
  pen.canvas.translate(0, -lift);
  if (look.shades) {
    pen.sunglasses();
  }
  if (look.santa) {
    pen.santaHat();
    return;
  }
  switch (look.world) {
    case World.spring:
      break;
    case World.summer:
      pen.summerHat(look.kind);
    case World.desert:
      look.gulf ? pen.headCloth() : pen.desertHat(look.kind);
    case World.autumn:
      pen.rainHat(look.kind);
    case World.winter:
      pen.winterHat(look.kind);
    case World.city:
      pen.cityHat(look.kind);
  }
}

/// A little round passenger dressed for its world, with its luggage; (0, 0) is where the feet stand. [hop] stretches
/// it, [blink] closes its eyes.
void paintPassenger(
  Canvas canvas,
  ArtPalette c,
  TrainColor color,
  PassengerLook look, {
  double scale = 1,
  double hop = 0,
  bool blink = false,
}) {
  canvas
    ..save()
    ..scale(scale, scale * (1 + hop * 0.12));
  final Bag? bag = look.bag;
  if (bag == Bag.backpack) {
    paintBackpack(canvas, c);
  }
  dressedPassenger(c, color, look).paint(canvas, -_half, -_top, colors: c);
  if (bag != null) {
    paintBag(canvas, c, bag);
  }
  if (!look.shades) {
    final double y = -7.2 - look.lift;
    if (blink) {
      canvas
        ..box(-1.6, y, 1.2, 0.5, c.ink)
        ..box(0.6, y, 1.2, 0.5, c.ink);
    } else {
      canvas
        ..disc(-0.8, y, 0.65, c.ink)
        ..disc(1.3, y, 0.65, c.ink);
    }
  }
  canvas.restore();
}

/// The breath of a passenger in the cold: a small cloud from the mouth now and then. [time] in seconds is its own for
/// every passenger; the canvas is where its feet stand.
void paintBreath(Canvas canvas, ArtPalette c, PassengerLook look, double time, {double scale = 1}) {
  const double every = 2.6;
  final double u = time % every / 1.3;
  if (u >= 1) {
    return;
  }
  final double fade = math.sin(math.min(1, u * 4) * math.pi / 2) * (1 - u);
  final Paint paint = Paint()..color = c.scene.breath.withValues(alpha: 0.95 * fade);
  final double y = (-5.6 - look.lift - u * 3.5) * scale;
  canvas
    ..drawCircle(Offset((3.2 + u * 5) * scale, y), (0.8 + u * 1.7) * scale, paint)
    ..drawCircle(Offset((4.6 + u * 7) * scale, y - 0.8 * scale), (0.5 + u * 1.2) * scale, paint);
}
