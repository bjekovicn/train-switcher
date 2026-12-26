import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/car_side_paint.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';
import '/ui/shared/widgets/painting/side/sprite_cache.dart';

enum _Form { box, steam, fast }

// A locomotive is longer than a car: this much of it is ahead of its place on the track.
const double _lead = 7;

/// What a locomotive is made of (its colours are its [LocoLivery]).
class _Shape {
  const _Shape(
    this.form, {
    this.nose = 20,
    this.pantograph = false,
    this.stack = false,
    this.grille = false,
    this.hazard = false,
    this.sleek = false,
    this.maglev = false,
  });

  final _Form form;

  /// Length of a fast train's nose.
  final double nose;
  final bool pantograph;
  final bool stack;
  final bool grille;
  final bool hazard;

  /// A steam engine in a smooth casing.
  final bool sleek;
  final bool maglev;
}

_Shape _shape(Locomotive l) => switch (l) {
  Locomotive.classic || Locomotive.night => const _Shape(_Form.box),
  Locomotive.steam || Locomotive.usa || Locomotive.gold => const _Shape(_Form.steam),
  Locomotive.diesel || Locomotive.hauler => const _Shape(_Form.box, grille: true, stack: true),
  Locomotive.electric || Locomotive.swiss || Locomotive.austrian => const _Shape(_Form.box, pantograph: true),
  Locomotive.shunter => const _Shape(_Form.box, grille: true, hazard: true),
  Locomotive.streamliner => const _Shape(_Form.steam, sleek: true),
  Locomotive.soko => const _Shape(_Form.fast, pantograph: true),
  Locomotive.turkey => const _Shape(_Form.fast, nose: 18),
  Locomotive.german => const _Shape(_Form.fast, nose: 17, pantograph: true),
  Locomotive.italian => const _Shape(_Form.fast, nose: 22),
  Locomotive.korea => const _Shape(_Form.fast, nose: 21),
  Locomotive.spain => const _Shape(_Form.fast, nose: 27),
  Locomotive.french => const _Shape(_Form.fast, nose: 19, pantograph: true),
  Locomotive.bullet => const _Shape(_Form.fast, nose: 29),
  Locomotive.china => const _Shape(_Form.fast, nose: 25),
  Locomotive.maglev => const _Shape(_Form.fast, nose: 32, maglev: true),
  Locomotive.comet => const _Shape(_Form.fast, nose: 24),
};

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

const double _outline = 1.5;
const List<double> _bogies = [-17, -8.5, 8, 16.5];
const List<double> _drivers = [-14, -1, 12];

Sprite _locoBody(ArtPalette c, Locomotive l) => SpriteCache.shared.get(('loco', l), 72, 46, resolution: 3, (canvas, _) {
  canvas.translate(36, 43);
  _paintBody(canvas, c, l);
});

/// A garage locomotive with turning wheels; (0, 0) is the rail under its middle. [x] is how far it has rolled.
/// [ghost] draws only the body, see-through (the trail of slow motion).
void paintSideLoco(Canvas canvas, ArtPalette c, Locomotive l, {double x = 0, double bob = 0, double? ghost}) {
  // moved forward, so its back end stands as far from the first car as the cars from each other
  canvas
    ..save()
    ..translate(_lead, 0)
    ..scale(trainScale);
  _loco(canvas, c, l, x, bob, ghost);
  canvas.restore();
}

void _loco(Canvas canvas, ArtPalette c, Locomotive l, double x, double bob, double? ghost) {
  final _Shape s = _shape(l);
  final double roll = x / 6;
  final Sprite body = _locoBody(c, l);
  if (ghost != null) {
    body.paint(canvas, -36, -43 + bob, alpha: ghost, colors: c);
    return;
  }
  if (s.form == _Form.steam) {
    final LocoLivery p = _livery(c.loco, l);
    body.paint(canvas, -36, -43 + bob, colors: c);
    for (final double w in _drivers) {
      paintWheel(canvas, c, w, -6, 6, roll, p.wheel ?? p.trim);
    }
    final double dx = math.cos(roll) * 2.2;
    final double dy = math.sin(roll) * 2.2 - 6;
    canvas
      ..line(_drivers.first + dx, dy, _drivers.last + dx, dy, c.ink, 3.4)
      ..line(_drivers.first + dx, dy, _drivers.last + dx, dy, c.loco.frameLight, 1.7);
    return;
  }
  if (s.maglev) {
    canvas
      ..box(-25, -7, 50, 4.5, c.ink, 2)
      ..box(-22, -3, 44, 1.2, c.loco.hover);
  } else {
    for (final double w in _bogies) {
      paintWheel(canvas, c, w, -3.9, 3.9, roll * 1.4);
    }
  }
  body.paint(canvas, -36, -43 + bob, colors: c);
}

void _paintBody(Canvas canvas, ArtPalette c, Locomotive l) {
  final _Shape s = _shape(l);
  final LocoLivery p = _livery(c.loco, l);
  switch (s.form) {
    case _Form.box:
      _box(canvas, c, s, p);
    case _Form.steam:
      _steam(canvas, c, s, p);
    case _Form.fast:
      _fast(canvas, c, s, p);
  }
}

// The darker lower edge: pale liveries get a cool grey, the others go towards the outline colour.
Color _tone(ArtPalette c, Color base) =>
    base.r > 0.87 && base.g > 0.78 ? Color.lerp(base, c.loco.paleShade, 0.5)! : c.darker(base, 0.28);

void _lamp(Canvas canvas, ArtPalette c, double x, double y, [double r = 2]) =>
    canvas.inkedDisc(x, y, r, c.loco.lamp, c.ink, 0.8);

void _pantograph(Canvas canvas, ArtPalette c, double x) => canvas.drawPath(
  Path()
    ..moveTo(x - 4, -28)
    ..lineTo(x + 3, -32.5)
    ..lineTo(x - 3, -37)
    ..moveTo(x - 8, -37.3)
    ..lineTo(x + 4, -37.3),
  pen(c.ink, 1.7),
);

// Lit windows in a dark band, from the left end of the body to [end].
void _windows(Canvas canvas, ArtPalette c, double left, double end, double step, double width) {
  canvas.box(left, -22.5, end - left, 6, c.loco.windowFrame, 2);
  for (double x = left + 1.5; x + width < end; x += step) {
    canvas.box(x, -21.3, width, 3.6, c.loco.window, 1);
  }
}

// A boxy locomotive with a slanted cab.
void _box(Canvas canvas, ArtPalette c, _Shape s, LocoLivery p) {
  final Path body = Path()
    ..moveTo(-26, -6)
    ..lineTo(-26, -24)
    ..quadraticBezierTo(-26, -28, -22, -28)
    ..lineTo(13, -28)
    ..quadraticBezierTo(17, -28, 19, -25)
    ..lineTo(25, -14)
    ..quadraticBezierTo(27, -10, 27, -6)
    ..close();
  canvas.box(-23, -7, 46, 4, c.ink);
  if (s.pantograph) {
    _pantograph(canvas, c, -12);
  }
  if (s.stack) {
    canvas.inked(roundedPath(-15, -32, 8, 6, 1.5), c.loco.stack, c.ink, 1.1);
  }
  canvas
    ..inked(body, p.main, c.ink, _outline)
    ..save()
    ..clipPath(body)
    ..box(-30, -29, 60, 4.4, p.roof ?? c.lighter(p.main, 0.4))
    ..box(-30, -10.5, 60, 6, p.skirt ?? _tone(c, p.main));
  final Color? line = p.line;
  if (line != null) {
    canvas.box(-30, -13.5, 60, 3, line);
  }
  if (s.hazard) {
    for (int i = 0; i < 4; i++) {
      final double x = 14.0 + i * 5;
      canvas.fillPath(polygon([(x, -5), (x + 2.5, -5), (x + 5.5, -10.5), (x + 3, -10.5)]), c.ink);
    }
  }
  canvas
    ..restore()
    ..inked(polygon(const [(8, -24), (16, -24), (20.5, -16), (8, -16)]), c.loco.windowFrame, c.ink, 0.7)
    ..fillPath(polygon(const [(9.5, -22.8), (15, -22.8), (17, -19), (9.5, -19)]), c.loco.glass);
  if (s.grille) {
    for (int i = 0; i < 6; i++) {
      canvas.box(-21.0 + i * 4, -22.5, 1.8, 7.5, c.ink.withValues(alpha: 0.55));
    }
  } else {
    _windows(canvas, c, -21, 3, 7.4, 6);
  }
  final Color? star = p.star;
  if (star != null) {
    canvas.fillPath(
      polygon([
        for (int i = 0; i < 10; i++)
          (
            4 + math.cos(-math.pi / 2 + i * math.pi / 5) * (i.isOdd ? 1.4 : 3.3),
            -11.5 + math.sin(-math.pi / 2 + i * math.pi / 5) * (i.isOdd ? 1.4 : 3.3),
          ),
      ]),
      star,
    );
  }
  _lamp(canvas, c, 24.5, -11);
}

// A steam engine: boiler, cab, one dome, one chimney.
void _steam(Canvas canvas, ArtPalette c, _Shape s, LocoLivery p) {
  final Color trim = p.trim ?? c.loco.frameLight;
  final Color frame = p.frame ?? c.loco.frame;
  canvas
    ..inked(roundedPath(-26, -11, 50, 5, 1.5), frame, c.ink, _outline)
    ..inked(polygon(const [(23, -9), (30, -2.5), (20, -2.5)]), p.pilot ?? trim, c.ink, 1.2);
  if (!s.sleek) {
    canvas
      ..inked(polygon(const [(12, -26), (11, -36), (19, -36), (18, -26)]), frame, c.ink, _outline)
      ..inked(roundedPath(9.5, -38, 11, 3.4, 1.5), trim, c.ink, 1.1)
      ..inked(roundedPath(-3, -31, 9, 9, 4.5), trim, c.ink, 1.2);
  }
  final Path boiler = s.sleek
      ? (Path()
          ..moveTo(-12, -8)
          ..lineTo(-12, -30)
          ..lineTo(8, -30)
          ..quadraticBezierTo(26, -28, 30, -8)
          ..close())
      : (Path()..addRRect(
          RRect.fromLTRBAndCorners(
            -12,
            -27,
            25,
            -9,
            topLeft: const Radius.circular(3),
            topRight: const Radius.circular(8),
            bottomRight: const Radius.circular(8),
            bottomLeft: const Radius.circular(3),
          ),
        ));
  canvas
    ..inked(boiler, p.main, c.ink, _outline)
    ..save()
    ..clipPath(boiler)
    ..box(-14, s.sleek ? -30 : -27, 50, 4, c.lighter(p.main, 0.3))
    ..box(-14, -13, 50, 6, _tone(c, p.main));
  if (s.sleek) {
    canvas.box(-14, -16, 50, 2.6, trim);
  } else {
    canvas.box(8, -28, 2.2, 20, trim);
    final Color? front = p.nose;
    if (front != null) {
      canvas.box(17, -28, 12, 20, front);
    }
  }
  canvas
    ..restore()
    ..inked(roundedPath(-27, -32, 17, 25, 2.5), p.main, c.ink, _outline)
    ..box(-26.8, -12, 16.6, 4.5, _tone(c, p.main))
    ..inked(roundedPath(-23, -27, 9.5, 8, 1.8), c.loco.window, c.ink, 1)
    ..inked(roundedPath(-29.5, -35, 21.5, 4.4, 2.2), p.roof ?? trim, c.ink, _outline);
  _lamp(canvas, c, s.sleek ? 24.5 : 26, -20.5, s.sleek ? 2 : 2.7);
}

// A high-speed train with a nose of [_Shape.nose] units.
void _fast(Canvas canvas, ArtPalette c, _Shape s, LocoLivery p) {
  final double n = s.nose;
  final double x0 = 30 - n;
  final Path body = Path()
    ..moveTo(-27, -5.5)
    ..lineTo(-27, -27.5)
    ..lineTo(x0, -27.5)
    ..cubicTo(x0 + n * 0.45, -27, 28, -18, 32, -10)
    ..quadraticBezierTo(33, -5.5, 28, -5.5)
    ..close();
  canvas.box(-23, -7, 44, 4, c.ink);
  if (s.pantograph) {
    _pantograph(canvas, c, -14);
  }
  canvas
    ..inked(body, p.main, c.ink, _outline)
    ..save()
    ..clipPath(body)
    ..box(-30, -28, 70, 3.6, p.roof ?? c.lighter(p.main, 0.4))
    ..box(-30, -9, 70, 5, p.skirt ?? _tone(c, p.main));
  final Color? line = p.line;
  if (line != null) {
    canvas.box(-30, -12.5, 70, 3.4, line);
  }
  final Color? nose = p.nose;
  if (nose != null) {
    canvas.fillPath(
      Path()
        ..moveTo(x0 + n * 0.5, -30)
        ..quadraticBezierTo(x0 + n * 0.35, -14, x0 + n * 0.7, -4)
        ..lineTo(40, -4)
        ..lineTo(40, -30)
        ..close(),
      nose,
    );
  }
  final double wx = x0 + n * 0.12;
  canvas
    ..fillPath(
      Path()
        ..moveTo(wx, -23.5)
        ..lineTo(wx + 7, -24)
        ..quadraticBezierTo(wx + n * 0.52 + 2, -21, wx + n * 0.55 + 3, -16.5)
        ..lineTo(wx + 1, -16.5)
        ..close(),
      c.loco.windowFrame,
    )
    ..restore()
    ..fillPath(polygon([(wx + 1.6, -22.3), (wx + 5.5, -22.3), (wx + 6.5, -19.2), (wx + 1.9, -19.2)]), c.loco.glass);
  _windows(canvas, c, -23.5, wx - 3, 7, 5.4);
  _lamp(canvas, c, 28.5, -11, 1.7);
}
