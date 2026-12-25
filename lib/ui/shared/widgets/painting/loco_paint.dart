import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/sketch.dart';

/// A garage locomotive is drawn this much longer than a car (toward the front).
const double locoExtra = 8;

/// One garage locomotive seen from above, centred on the origin and facing +x (the same drawing as the test app).
/// [length] already includes [locoExtra]. [t] is the time in seconds for the small animations (sparks, glow, shine);
/// [lights] (0..1) turns on the night express's windows at night and in tunnels.
/// The classic locomotive is drawn by the caller with `paintCar`, as before the garage.
void paintLoco(
  Canvas canvas,
  AppColors colors,
  LocoColors c,
  Locomotive id, {
  required double length,
  required double width,
  double t = 0,
  double lights = 0,
  double alpha = 1,
}) {
  final _Loco d = _Loco(Sketch(canvas, alpha: alpha), colors, c, length, width);
  switch (id) {
    case Locomotive.classic:
      break;
    case Locomotive.steam:
      d.steam();
    case Locomotive.diesel:
      d.diesel();
    case Locomotive.electric:
      d.electric(t);
    case Locomotive.soko:
      d.soko();
    case Locomotive.night:
      d.night(lights);
    case Locomotive.streamliner:
      d.streamliner();
    case Locomotive.usa:
      d.usa();
    case Locomotive.turkey:
      d.turkey();
    case Locomotive.swiss:
      d.swiss();
    case Locomotive.austrian:
      d.austrian();
    case Locomotive.german:
      d.german();
    case Locomotive.italian:
      d.italian();
    case Locomotive.korea:
      d.korea();
    case Locomotive.spain:
      d.spain();
    case Locomotive.french:
      d.french();
    case Locomotive.bullet:
      d.bullet();
    case Locomotive.china:
      d.china();
    case Locomotive.maglev:
      d.maglev(t);
    case Locomotive.shunter:
      d.shunter();
    case Locomotive.hauler:
      d.hauler();
    case Locomotive.comet:
      d.comet();
    case Locomotive.gold:
      d.gold(t);
  }
}

/// The shadow under a garage locomotive (centred like the car, before the shift by half of [locoExtra]). It takes
/// the nose's shape, so nothing dark sticks out in front of a pointed nose (Nick 6.12.).
void paintLocoShadow(
  Canvas canvas,
  AppColors colors,
  LocoColors livery, {
  required double length,
  required double width,
  double alpha = 1,
}) {
  final double hl = length / 2 - 2;
  final double hw = width / 2 - 0.5;
  final Sketch s = Sketch(canvas, alpha: alpha)
    ..save()
    ..translate(locoExtra / 2 - 1, 3)
    ..fillStyle = colors.shade.withValues(alpha: 0.28);
  _Loco(s, colors, livery, length, width).body(hl, hw, 16, 0.85);
  s
    ..fill()
    ..restore();
}

/// The thin trim a passenger car gets in the locomotive's style (null = none).
Color? locoTrim(LocoColors c, Locomotive id) => switch (id) {
  Locomotive.classic => null,
  Locomotive.steam || Locomotive.usa => c.steelDark,
  Locomotive.diesel => c.dieselCab,
  Locomotive.electric => c.electricTrim,
  Locomotive.night => c.nightGold,
  Locomotive.gold => c.goldTrim,
  Locomotive.shunter => c.shunterCab,
  Locomotive.hauler => c.haulerHood,
  Locomotive.comet => c.cometBlue,
  Locomotive.soko => c.sokoBlue,
  Locomotive.streamliner => c.streamlinerBlue,
  Locomotive.swiss => c.swissRed,
  Locomotive.austrian => c.austrianGrey,
  Locomotive.german => c.germanWhite,
  Locomotive.italian => c.italianRed,
  Locomotive.french => c.frenchBlue,
  Locomotive.bullet => c.bulletWhite,
  Locomotive.china => c.chinaWhite,
  Locomotive.maglev => c.maglevBlue,
  Locomotive.turkey => c.turkeyRed,
  Locomotive.korea => c.koreaBlue,
  Locomotive.spain => c.spainRed,
};

class _Loco {
  _Loco(this.s, this.colors, this.c, this.l, this.w) : hl = l / 2, hw = w / 2;

  final Sketch s;
  final AppColors colors;
  final LocoColors c;
  final double l;
  final double w;
  final double hl;
  final double hw;

  Color shade(Color base, double f) => PaintKit.shade(colors, base, f);

  // ---------- helpers (the same as the test app) ----------

  // a rounded box whose front is `nose` long and pointed by `r` (0 = flat, 1 = round)
  void body(double hl, double hw, double nose, double r) {
    s
      ..beginPath()
      ..moveTo(-hl + 4, -hw)
      ..lineTo(hl - nose, -hw)
      ..quadraticCurveTo(hl + 1.5, -hw * (1 - r), hl + 1.5, 0)
      ..quadraticCurveTo(hl + 1.5, hw * (1 - r), hl - nose, hw)
      ..lineTo(-hl + 4, hw)
      ..quadraticCurveTo(-hl, hw, -hl, hw - 4)
      ..lineTo(-hl, -hw + 4)
      ..quadraticCurveTo(-hl, -hw, -hl + 4, -hw);
  }

  // the body: colour lit from above (lighter along the roof line, darker at the sides) and a thin dark edge
  void bodyFill(Color base) {
    final Color side = shade(base, -0.22);
    s
      ..fillGradient(0, -hw, 0, hw, [side, base, shade(base, 0.1), base, side], const [0, 0.28, 0.5, 0.72, 1])
      ..fill()
      ..strokeStyle = shade(base, -0.5)
      ..lineWidth = 0.8
      ..stroke();
  }

  void headlight(double x, double y, double r, double glow) {
    s
      ..shadow(c.lampGlow, glow)
      ..fillStyle = c.lamp
      ..beginPath()
      ..arc(x, y, r)
      ..fill()
      ..noShadow();
  }

  void tailLights() {
    s.fillStyle = c.tailLight;
    for (final double sd in const [-1, 1]) {
      s
        ..beginPath()
        ..arc(-hl + 1.4, sd * (hw - 4), 1.1)
        ..fill();
    }
  }

  // glass with a light streak
  void glass(double x, double y, double gw, double gh, double r) {
    s
      ..fillStyle = c.glass
      ..roundRect(x, y, gw, gh, r)
      ..fill()
      ..fillStyle = c.glassShine
      ..roundRect(x + gw * 0.25, y + gh * 0.12, math.max(0.8, gw * 0.22), gh * 0.5, r * 0.5)
      ..fill();
  }

  void fan(double x, double y, double r, Color base) {
    s
      ..fillStyle = shade(base, -0.45)
      ..beginPath()
      ..arc(x, y, r)
      ..fill()
      ..strokeStyle = shade(base, -0.15)
      ..lineWidth = 0.7
      ..beginPath()
      ..arc(x, y, r * 0.75)
      ..stroke()
      ..beginPath()
      ..moveTo(x - r * 0.7, y)
      ..lineTo(x + r * 0.7, y)
      ..moveTo(x, y - r * 0.7)
      ..lineTo(x, y + r * 0.7)
      ..stroke();
  }

  void grille(double x, double y, double gw, double gh, int n, Color col) {
    s
      ..strokeStyle = col
      ..lineWidth = 0.7;
    for (int i = 0; i < n; i++) {
      final double xx = x + (i + 0.5) * gw / n;
      s.line(xx, y, xx, y + gh);
    }
  }

  // a pantograph seen from above: base frame, a diamond of arms and the contact strip across the roof
  void panto(double x, double hw, bool up) {
    final double reach = up ? 6.5 : 3.5;
    s
      ..strokeStyle = c.pantoFrame
      ..lineWidth = 1
      ..strokeRect(x - 4, -hw * 0.42, 8, hw * 0.84)
      ..strokeStyle = c.pantoArm
      ..lineWidth = 1.1
      ..beginPath()
      ..moveTo(x - 4, 0)
      ..lineTo(x + reach - 4, -hw * 0.3)
      ..moveTo(x - 4, 0)
      ..lineTo(x + reach - 4, hw * 0.3)
      ..stroke()
      ..strokeStyle = c.pantoStrip
      ..lineWidth = 1.6
      ..line(x + reach - 4, -hw * 0.62, x + reach - 4, hw * 0.62)
      ..fillStyle = c.pantoInsulator;
    for (final double sd in const [-1, 1]) {
      s
        ..beginPath()
        ..arc(x - 4, sd * hw * 0.42, 1.1)
        ..fill();
    }
  }

  void roofBox(double x, double y, double bw, double bh, Color base) {
    s
      ..fillStyle = shade(base, -0.12)
      ..roundRect(x, y, bw, bh, 1.5)
      ..fill()
      ..strokeStyle = shade(base, -0.35)
      ..lineWidth = 0.6
      ..stroke();
    grille(x + 1, y + 1, bw - 2, bh - 2, math.max(2, (bw / 2.2).round()), shade(base, -0.3));
  }

  // steam: driving wheels peeking at both sides and the coupling rod joining them
  void steamWheels(double hw, List<double> xs, Color tyre, Color hub) {
    for (final double sd in const [-1, 1]) {
      for (final double x in xs) {
        s
          ..fillStyle = tyre
          ..roundRect(x - 4.6, sd * hw - 2.3, 9.2, 4.6, 2.2)
          ..fill()
          ..fillStyle = hub
          ..beginPath()
          ..arc(x, sd * hw, 1.1)
          ..fill();
      }
      s
        ..strokeStyle = c.silver
        ..lineWidth = 1
        ..line(xs.first, sd * (hw + 1.6), xs.last, sd * (hw + 1.6));
    }
  }

  void boiler(double x0, double x1, double hw, Color dark, Color mid) {
    s
      ..fillGradient(0, -hw, 0, hw, [dark, mid, dark], const [0, 0.5, 1])
      ..roundRect(x0, -hw, x1 - x0, hw * 2, hw)
      ..fill();
  }

  void star(double x, double y, double r, Color col) {
    s
      ..fillStyle = col
      ..beginPath();
    for (int i = 0; i < 10; i++) {
      final double a = -math.pi / 2 + i * math.pi / 5;
      final double q = i.isOdd ? r * 0.42 : r;
      if (i == 0) {
        s.moveTo(x + math.cos(a) * q, y + math.sin(a) * q);
      } else {
        s.lineTo(x + math.cos(a) * q, y + math.sin(a) * q);
      }
    }
    s.fill();
  }

  void dot(double x, double y, double r, Color col) {
    s
      ..fillStyle = col
      ..beginPath()
      ..arc(x, y, r)
      ..fill();
  }

  void box(double x, double y, double bw, double bh, double r, Color col) {
    s
      ..fillStyle = col
      ..roundRect(x, y, bw, bh, r)
      ..fill();
  }

  void oval(double x, double y, double rx, double ry, Color col) {
    s
      ..fillStyle = col
      ..beginPath()
      ..ellipse(x, y, rx, ry)
      ..fill();
  }

  // a dark windscreen that follows the nose: from x0 at the sides to xf in front
  void windscreen(double x0, double side, double xf, double bulge, Color col) {
    s
      ..fillStyle = col
      ..beginPath()
      ..moveTo(x0, -hw + side)
      ..quadraticCurveTo(xf, -hw + bulge, xf, 0)
      ..quadraticCurveTo(xf, hw - bulge, x0, hw - side)
      ..closePath()
      ..fill();
  }

  // ---------- the locomotives ----------

  void steam() {
    steamWheels(hw, const [-12, -1, 10], c.wheelRed, c.wheelRedHub);
    s.fillStyle = c.steamBlack;
    body(hl, hw - 1, 6, 0.55);
    s.fill();
    boiler(-hl + 15, hl - 3, hw - 4, c.boilerDark, c.boilerMid);
    box(hl - 8, -hw + 4.5, 6, w - 9, 3, c.smokebox);
    s.fillStyle = c.brass;
    for (final double x in const [-4, 5, 13]) {
      s.fillRect(x, -hw + 4.2, 1.3, w - 8.4);
    }
    dot(1, 0, 3, c.dome);
    dot(0.3, -0.8, 1.1, c.domeShine);
    dot(-7, 0, 2.4, c.sandDome);
    dot(hl - 13, 0, 3.6, c.chimney);
    s
      ..strokeStyle = c.chimneyRim
      ..lineWidth = 1.2
      ..stroke();
    box(-hl + 1.5, -hw + 1.5, 14, w - 3, 3, c.steamCab);
    box(-hl + 4, -hw + 4, 9, w - 8, 2.5, c.steamCabRoof);
    dot(-hl + 15.5, 0, 1, c.whistle);
    box(hl - 1.5, -hw + 3, 3, w - 6, 1, c.wheelRed);
    tailLights();
    headlight(hl - 5, 0, 2.6, 12);
  }

  void diesel() {
    s.roundRect(-hl, -hw, l + 1, w, 3);
    bodyFill(c.dieselOrange);
    s
      ..fillStyle = c.dieselWalkway
      ..fillRect(-hl + 2, -hw + 1.2, l - 3, 1.4)
      ..fillRect(-hl + 2, hw - 2.6, l - 3, 1.4);
    box(-hl + 3, -hw + 5, l - 22, w - 10, 2, c.dieselHood);
    grille(-hl + 4, -hw + 6, 14, w - 12, 7, c.dieselGrille);
    fan(-hl + 23, 0, 4.2, c.dieselHood);
    box(-hl + 29, -2, 4, 4, 1, c.exhaust);
    box(hl - 17, -hw + 2.5, 13, w - 5, 2.5, c.dieselCab);
    box(hl - 15, -hw + 5, 8, w - 10, 2, c.dieselCabRoof);
    s
      ..fillStyle = c.silver
      ..beginPath()
      ..arc(hl - 11, -hw + 6.5, 1)
      ..arc(hl - 11, hw - 6.5, 1)
      ..fill();
    glass(hl - 6.5, -hw + 4.5, 2.6, w - 9, 1);
    // yellow and black warning stripes on the front
    s
      ..save()
      ..beginPath()
      ..rect(hl - 3.5, -hw, 5, w)
      ..clip();
    for (double y = -hw - 6; y < hw + 6; y += 6) {
      s
        ..fillStyle = (y / 6 + 0.5).floor().isOdd ? c.warningBlack : c.warningYellow
        ..beginPath()
        ..moveTo(hl - 4, y)
        ..lineTo(hl + 2, y + 6)
        ..lineTo(hl + 2, y + 9)
        ..lineTo(hl - 4, y + 3)
        ..fill();
    }
    s.restore();
    tailLights();
    headlight(hl, -hw + 5, 2, 8);
    headlight(hl, hw - 5, 2, 8);
  }

  void electric(double t) {
    body(hl, hw, 8, 0.45);
    bodyFill(c.electricBlue);
    box(-hl + 4, -hw + 4.5, l - 9, w - 9, 3, c.electricRoof);
    s
      ..strokeStyle = c.electricSeam
      ..lineWidth = 0.6;
    for (final double x in [-hl + 14, 0, hl - 14]) {
      s.line(x, -hw + 5, x, hw - 5);
    }
    roofBox(-4, -3, 8, 6, c.electricBox);
    panto(-hl + 12, hw, false);
    panto(hl - 15, hw, true);
    if (math.sin(t * 7) > 0.93) {
      s
        ..shadow(c.spark, 8)
        ..fillStyle = c.sparkCore
        ..beginPath()
        ..arc(hl - 12.5, -hw + 5, 1.6)
        ..fill()
        ..noShadow();
    }
    glass(hl - 6, -hw + 4, 3.2, w - 8, 1.2);
    glass(-hl + 1.2, -hw + 5, 2.4, w - 10, 1);
    headlight(hl - 0.5, -hw + 6, 2, 8);
    headlight(hl - 0.5, hw - 6, 2, 8);
  }

  void soko() {
    // three sections along the body like the flag (Nick, 9.12.): red at the nose, blue in the middle, white at the back
    final double part = (l + 1.5) / 3;
    final List<Color> flag = [c.sokoRed, c.sokoBlue, c.sokoWhite];
    for (int k = 0; k < 3; k++) {
      s.save();
      s
        ..beginPath()
        ..rect(hl + 1.5 - part * (k + 1), -hw - 1, part, w + 2)
        ..clip();
      body(hl, hw, 15, 0.8);
      bodyFill(flag[k]);
      s.restore();
    }
    roofBox(-hl + 4, -3.5, 9, 7, c.sokoBox);
    roofBox(-2, -3.5, 7, 7, c.sokoBox);
    panto(hl - 19, hw - 2, true);
    // a falcon's wing on the nose: two white feathers sweeping back
    s
      ..fillStyle = c.white
      ..beginPath()
      ..moveTo(hl - 4, 0)
      ..quadraticCurveTo(hl - 9, -6, hl - 16, -5.5)
      ..quadraticCurveTo(hl - 10, -3, hl - 8, 0)
      ..quadraticCurveTo(hl - 10, 3, hl - 16, 5.5)
      ..quadraticCurveTo(hl - 9, 6, hl - 4, 0)
      ..fill();
    glass(hl - 9.5, -hw + 7, 4.5, w - 14, 2);
    tailLights();
    headlight(hl, -hw + 7, 1.8, 8);
    headlight(hl, hw - 7, 1.8, 8);
  }

  void night(double lights) {
    body(hl, hw, 8, 0.5);
    bodyFill(c.nightBlue);
    s
      ..strokeStyle = c.nightGold
      ..lineWidth = 1
      ..roundRect(-hl + 2.5, -hw + 2.5, l - 6, w - 5, 5)
      ..stroke();
    box(-hl + 5, -hw + 6.5, l - 16, w - 13, 3, c.nightRoof);
    s
      ..strokeStyle = c.nightRib
      ..lineWidth = 0.6;
    for (double x = -hl + 8; x < hl - 12; x += 5) {
      s.line(x, -hw + 7, x, hw - 7);
    }
    for (final double sd in const [-1, 1]) {
      for (final double x in const [-18, -12, -6, 0, 6]) {
        box(x, sd * (hw - 4.5) - 1.6, 4, 3.2, 1, c.nightWindow);
        if (lights > 0) {
          final double a = s.alpha;
          s
            ..alpha = a * lights
            ..shadow(c.nightLampGlow, 6);
          box(x, sd * (hw - 4.5) - 1.6, 4, 3.2, 1, c.nightLamp);
          s
            ..noShadow()
            ..alpha = a;
        }
      }
    }
    star(hl - 14, 0, 3.2, c.nightGold);
    glass(hl - 7, -hw + 5, 3.2, w - 10, 1.4);
    tailLights();
    headlight(hl - 2, 0, 3, 12 + 18 * lights);
  }

  void streamliner() {
    steamWheels(hw, const [-11, -1, 9], c.streamlinerWheel, c.streamlinerHub);
    // skirted blue body with a wedge nose, silver lining, black cab at the back
    body(hl, hw - 0.5, 17, 0.93);
    bodyFill(c.streamlinerBlue);
    boiler(-hl + 13, hl - 13, hw - 4, c.streamlinerDark, c.streamlinerLight);
    s
      ..strokeStyle = c.silverLine
      ..lineWidth = 0.9;
    for (final double sd in const [-1, 1]) {
      s
        ..beginPath()
        ..moveTo(-hl + 13, sd * (hw - 2))
        ..lineTo(hl - 14, sd * (hw - 2))
        ..quadraticCurveTo(hl - 4, sd * (hw - 4), hl, 0)
        ..stroke();
    }
    oval(hl - 15, 0, 2.2, 3.4, c.streamlinerChimney);
    dot(-2, 0, 2.2, c.dome);
    box(-hl + 1.5, -hw + 1.5, 12, w - 3, 3, c.streamlinerCab);
    box(-hl + 3.5, -hw + 4, 8, w - 8, 2, c.streamlinerCabRoof);
    // a round brass plaque on the nose and the chime whistle
    dot(hl - 6.5, 0, 2.1, c.brass);
    dot(hl - 6.5, 0, 1.1, c.brassDark);
    s
      ..fillStyle = c.whistle
      ..fillRect(hl - 20, -0.6, 3, 1.2);
    tailLights();
    headlight(hl, -3.5, 1.6, 8);
    headlight(hl, 3.5, 1.6, 8);
  }

  void usa() {
    steamWheels(hw, const [-15, -7, 1, 9], c.usaTyre, c.steelDark);
    s.fillStyle = c.steamBlack;
    body(hl - 3, hw - 1, 5, 0.4);
    s.fill();
    boiler(-hl + 13, hl - 6, hw - 4, c.boilerDark, c.usaBoiler);
    box(hl - 12, -hw + 4.5, 7, w - 9, 4, c.usaSmokebox);
    dot(hl - 8.5, 0, 2.4, c.usaSmokeboxDoor);
    dot(1, 0, 2.6, c.dome);
    dot(0.4, -0.7, 0.9, c.domeShine);
    for (final double x in const [-6, 6]) {
      dot(x, 0, 2.3, c.sandDome);
    }
    for (final double sd in const [-1, 1]) {
      box(-3, sd * (hw - 4.2) - 1.6, 8, 3.2, 1.6, c.usaPump);
    }
    dot(hl - 16, 0, 3.2, c.chimney);
    box(-hl + 1.5, -hw + 2, 12, w - 4, 3, c.steelDark);
    box(-hl + 3.5, -hw + 4.5, 8, w - 9, 2, c.usaPump);
    // cow-catcher
    s
      ..fillStyle = c.streamlinerWheel
      ..beginPath()
      ..moveTo(hl - 5, -hw + 3)
      ..lineTo(hl + 2, 0)
      ..lineTo(hl - 5, hw - 3)
      ..closePath()
      ..fill()
      ..strokeStyle = c.cowCatcherBars
      ..lineWidth = 0.8;
    for (double y = -hw + 5; y < hw - 4; y += 2.6) {
      s.line(hl - 5, y, hl + 1.5, y * 0.35);
    }
    tailLights();
    headlight(hl - 8.5, 0, 3, 14);
  }

  void swiss() {
    body(hl, hw, 9, 0.5);
    bodyFill(c.swissRed);
    box(-hl + 4, -hw + 5, l - 13, w - 10, 3, c.swissRoof);
    s
      ..strokeStyle = c.white
      ..lineWidth = 0.8
      ..roundRect(-hl + 3, -hw + 3.6, l - 11, w - 7.2, 3.5)
      ..stroke();
    roofBox(-6, -3, 12, 6, c.swissBox);
    panto(-hl + 12, hw - 1, false);
    panto(hl - 14, hw - 1, true);
    glass(hl - 7.5, -hw + 4, 4, w - 8, 1.6);
    glass(-hl + 1, -hw + 5, 2.2, w - 10, 1);
    headlight(hl + 0.5, -hw + 6, 1.8, 8);
    headlight(hl + 0.5, hw - 6, 1.8, 8);
    headlight(hl + 1.2, 0, 1.6, 6);
  }

  void austrian() {
    body(hl, hw, 12, 0.72);
    bodyFill(c.austrianGrey);
    box(-hl + 2, -hw + 4.5, l - 13, w - 9, 3, c.austrianRed);
    box(-hl + 4, -4, l - 18, 8, 2, c.austrianRoof);
    roofBox(-hl + 6, -2.8, 8, 5.6, c.austrianBox);
    panto(hl - 18, hw - 2, true);
    s
      ..strokeStyle = c.silver
      ..lineWidth = 0.6
      ..beginPath()
      ..moveTo(-hl + 2, -hw + 4.5)
      ..lineTo(hl - 12, -hw + 4.5)
      ..moveTo(-hl + 2, hw - 4.5)
      ..lineTo(hl - 12, hw - 4.5)
      ..stroke();
    glass(hl - 9, -hw + 6, 4.5, w - 12, 2);
    tailLights();
    headlight(hl, -hw + 6, 1.8, 8);
    headlight(hl, hw - 6, 1.8, 8);
  }

  void german() {
    body(hl, hw, 17, 0.86);
    bodyFill(c.germanWhite);
    box(-hl + 3, -hw + 7, l - 20, w - 14, 3, c.germanRoof);
    roofBox(-hl + 5, -3, 8, 6, c.germanBox);
    panto(-2, hw - 3, true);
    s
      ..fillStyle = c.germanRed
      ..fillRect(-hl + 2, -hw + 0.8, l - 18, 1.6)
      ..fillRect(-hl + 2, hw - 2.4, l - 18, 1.6)
      ..fillStyle = c.germanWindows
      ..fillRect(-hl + 4, -hw + 3, l - 22, 1.4)
      ..fillRect(-hl + 4, hw - 4.4, l - 22, 1.4);
    windscreen(hl - 16, 6, hl - 4, 7, c.glass);
    oval(hl - 11, -3, 3.5, 1.2, c.glassShineSoft);
    tailLights();
    headlight(hl, -hw + 7, 1.6, 8);
    headlight(hl, hw - 7, 1.6, 8);
  }

  void italian() {
    body(hl, hw, 20, 0.9);
    bodyFill(c.italianRed);
    s
      ..fillStyle = c.italianSilver
      ..fillRect(-hl + 2, -hw + 2, l - 22, 1.8)
      ..fillRect(-hl + 2, hw - 3.8, l - 22, 1.8)
      // a silver arrow along the roof spine
      ..fillStyle = c.italianArrow
      ..beginPath()
      ..moveTo(-hl + 3, -1.2)
      ..lineTo(hl - 22, -1.2)
      ..lineTo(hl - 17, 0)
      ..lineTo(hl - 22, 1.2)
      ..lineTo(-hl + 3, 1.2)
      ..fill();
    roofBox(-hl + 6, -4.5, 7, 3, c.italianBox);
    roofBox(-hl + 6, 1.5, 7, 3, c.italianBox);
    panto(-4, hw - 3, true);
    s
      ..fillStyle = c.italianNose
      ..beginPath()
      ..moveTo(hl - 19, -hw + 5)
      ..quadraticCurveTo(hl - 2, -hw + 7, hl + 1, 0)
      ..quadraticCurveTo(hl - 2, hw - 7, hl - 19, hw - 5)
      ..closePath()
      ..fill();
    oval(hl - 12, -3, 4, 1.3, c.glassShineFaint);
    tailLights();
    headlight(hl - 2, -3.2, 1.5, 8);
    headlight(hl - 2, 3.2, 1.5, 8);
  }

  void french() {
    body(hl, hw, 16, 0.8);
    bodyFill(c.silver);
    s
      ..fillStyle = c.frenchBlue
      ..beginPath()
      ..moveTo(-hl + 2, -hw + 5)
      ..lineTo(hl - 16, -hw + 5)
      ..quadraticCurveTo(hl - 5, -hw + 7, hl - 5, 0)
      ..quadraticCurveTo(hl - 5, hw - 7, hl - 16, hw - 5)
      ..lineTo(-hl + 2, hw - 5)
      ..closePath()
      ..fill();
    roofBox(-hl + 4, -3, 9, 6, c.frenchBox);
    panto(-3, hw - 3, true);
    s
      ..strokeStyle = c.frenchRed
      ..lineWidth = 1.4
      ..beginPath()
      ..moveTo(hl - 13, -hw + 3)
      ..quadraticCurveTo(hl + 0.5, -hw + 6, hl + 0.5, 0)
      ..quadraticCurveTo(hl + 0.5, hw - 6, hl - 13, hw - 3)
      ..stroke();
    oval(hl - 9.5, 0, 2.8, hw - 8.5, c.glass);
    oval(hl - 10, -2.5, 1, 2.2, c.glassShine40);
    tailLights();
    headlight(hl, -hw + 7, 1.6, 8);
    headlight(hl, hw - 7, 1.6, 8);
  }

  // white high-speed trains with a band and a line along the sides that sweep into the nose
  void bandAndLine(double nose, Color band, double bandW, Color line, double lineW, List<double> b, List<double> n) {
    for (final double sd in const [-1, 1]) {
      s
        ..strokeStyle = band
        ..lineWidth = bandW
        ..beginPath()
        ..moveTo(-hl + 2, sd * (hw - b[0]))
        ..lineTo(hl - nose, sd * (hw - b[0]))
        ..quadraticCurveTo(hl - b[1], sd * (hw - b[2]), hl - b[3], sd * b[4])
        ..stroke()
        ..strokeStyle = line
        ..lineWidth = lineW
        ..beginPath()
        ..moveTo(-hl + 2, sd * (hw - n[0]))
        ..lineTo(hl - n[1], sd * (hw - n[0]))
        ..quadraticCurveTo(hl - n[2], sd * (hw - n[3]), hl - n[4], sd * n[5])
        ..stroke();
    }
  }

  void bullet() {
    body(hl, hw, 21, 0.9);
    bodyFill(c.bulletWhite);
    s
      ..strokeStyle = c.bulletBlue
      ..lineWidth = 2.4;
    for (final double sd in const [-1, 1]) {
      s
        ..beginPath()
        ..moveTo(-hl + 2, sd * (hw - 3))
        ..lineTo(hl - 21, sd * (hw - 3))
        ..quadraticCurveTo(hl - 6, sd * (hw - 5), hl - 1, sd * 2.5)
        ..stroke();
    }
    s
      ..strokeStyle = c.bulletLine
      ..lineWidth = 0.8;
    for (final double sd in const [-1, 1]) {
      s.line(-hl + 2, sd * (hw - 5.2), hl - 22, sd * (hw - 5.2));
    }
    box(-hl + 4, -3.5, 16, 7, 3.5, c.bulletFairing);
    panto(-hl + 13, 5.5, true);
    windscreen(hl - 20, 7, hl - 7, 8, c.glass);
    s
      ..strokeStyle = c.bulletEdge
      ..lineWidth = 0.6
      ..stroke();
    oval(hl - 14, -3, 4, 1.3, c.glassShine40);
    tailLights();
    headlight(hl + 0.5, -2.5, 1.6, 8);
    headlight(hl + 0.5, 2.5, 1.6, 8);
  }

  void china() {
    body(hl, hw, 19, 0.88);
    bodyFill(c.chinaWhite);
    bandAndLine(19, c.chinaRed, 2.6, c.chinaGold, 0.9, const [3.2, 5, 5, 0, 1.5], const [5.6, 20, 9, 6.5, 5, 2.5]);
    box(-hl + 4, -4, 18, 8, 3, c.chinaFairing);
    roofBox(-hl + 6, -2.5, 6, 5, c.hsBox);
    panto(-hl + 18, 6.5, true);
    windscreen(hl - 18, 7.5, hl - 5, 9, c.glass);
    oval(hl - 12, -2.6, 3.6, 1.2, c.glassShine40);
    tailLights();
    headlight(hl, -2.5, 1.6, 8);
    headlight(hl, 2.5, 1.6, 8);
  }

  void maglev(double t) {
    // no wheels: it floats, with an even glow all round the body (the same outline, blurred), pulsing a little
    final double k = 0.6 + 0.4 * math.sin(t * 5);
    s
      ..save()
      ..shadow(c.maglevGlow.withValues(alpha: 0.55 + 0.3 * k), 9)
      ..fillStyle = c.maglevWhite;
    body(hl, hw, 27, 0.97);
    s
      ..fill()
      ..restore();
    body(hl, hw, 27, 0.97);
    bodyFill(c.maglevWhite);
    s.fillStyle = c.maglevBlue;
    for (final double sd in const [-1, 1]) {
      s
        ..beginPath()
        ..moveTo(-hl + 2, sd * (hw - 1.4))
        ..lineTo(hl - 27, sd * (hw - 1.4))
        ..quadraticCurveTo(hl - 6, sd * (hw - 3), hl + 1, 0)
        ..lineTo(hl - 4, 0)
        ..quadraticCurveTo(hl - 11, sd * (hw - 6), hl - 27, sd * (hw - 4.4))
        ..lineTo(-hl + 2, sd * (hw - 4.4))
        ..fill();
    }
    // a glowing line along the spine
    s
      ..save()
      ..shadow(c.spark, 6)
      ..strokeStyle = c.spark.withValues(alpha: 0.6 + 0.4 * k)
      ..lineWidth = 1.2
      ..line(-hl + 4, 0, hl - 26, 0)
      ..restore();
    oval(hl - 23, 0, 4.6, hw - 8.5, c.glass);
    oval(hl - 24, -2, 1.6, 2.2, c.glassShine);
    tailLights();
    headlight(hl - 1, 0, 1.4, 10);
  }

  void turkey() {
    // Turkish high-speed: white, a red band with a turquoise line under it, a rounded pointed nose
    body(hl, hw, 19, 0.9);
    bodyFill(c.chinaWhite);
    bandAndLine(
      19,
      c.turkeyRed,
      2.6,
      c.turkeyTurquoise,
      0.9,
      const [3, 6, 4.2, 0.5, 1.8],
      const [5.5, 20, 9, 6.4, 5, 2.6],
    );
    box(-hl + 4, -3.5, 17, 7, 3.5, c.hsFairing);
    roofBox(-hl + 6, -2.5, 5, 5, c.hsBox);
    panto(-hl + 16, 5.5, true);
    windscreen(hl - 18, 7.5, hl - 5.5, 8.5, c.glass);
    oval(hl - 12, -2.6, 3.4, 1.2, c.glassShine40);
    tailLights();
    headlight(hl + 0.5, -2.4, 1.5, 8);
    headlight(hl + 0.5, 2.4, 1.5, 8);
  }

  void korea() {
    // Korean high-speed: white, a deep blue band with a sky-blue line, a long pointed nose
    body(hl, hw, 21, 0.92);
    bodyFill(c.koreaWhite);
    bandAndLine(21, c.koreaBlue, 2.6, c.koreaSky, 0.9, const [3, 7, 4, 1, 1.8], const [5.4, 21, 10, 6.2, 6, 2.6]);
    box(-hl + 4, -3.5, 17, 7, 3.5, c.hsFairing);
    panto(-hl + 15, 5.5, true);
    windscreen(hl - 19, 7.5, hl - 6, 8.5, c.glass);
    oval(hl - 13, -2.6, 3.6, 1.2, c.glassShine40);
    tailLights();
    headlight(hl + 0.5, -2.2, 1.5, 8);
    headlight(hl + 0.5, 2.2, 1.5, 8);
  }

  void spain() {
    // Spanish high-speed with the wide, flat "duck bill" nose: white, a dark red and orange band
    s
      ..beginPath()
      ..moveTo(-hl + 4, -hw)
      ..lineTo(hl - 22, -hw)
      ..quadraticCurveTo(hl - 6, -hw + 1, hl + 1.5, -hw + 6)
      ..quadraticCurveTo(hl + 3, 0, hl + 1.5, hw - 6)
      ..quadraticCurveTo(hl - 6, hw - 1, hl - 22, hw)
      ..lineTo(-hl + 4, hw)
      ..quadraticCurveTo(-hl, hw, -hl, hw - 4)
      ..lineTo(-hl, -hw + 4)
      ..quadraticCurveTo(-hl, -hw, -hl + 4, -hw);
    bodyFill(c.spainWhite);
    s
      ..fillStyle = c.spainRed
      ..fillRect(-hl + 2, -hw + 1, l - 25, 2.2)
      ..fillRect(-hl + 2, hw - 3.2, l - 25, 2.2)
      ..fillStyle = c.spainOrange
      ..fillRect(-hl + 2, -hw + 3.4, l - 26, 0.9)
      ..fillRect(-hl + 2, hw - 4.3, l - 26, 0.9);
    box(-hl + 4, -3.5, 16, 7, 3.5, c.spainFairing);
    panto(-hl + 14, 5.5, true);
    // the cockpit sits high behind the long bill
    oval(hl - 17, 0, 3.2, hw - 6.5, c.glass);
    oval(hl - 17.5, -3, 1.1, 2.4, c.glassShine40);
    s
      ..strokeStyle = c.silver
      ..lineWidth = 0.6
      ..beginPath()
      ..moveTo(hl - 13, -hw + 5)
      ..quadraticCurveTo(hl - 2, -hw + 7, hl, 0)
      ..quadraticCurveTo(hl - 2, hw - 7, hl - 13, hw - 5)
      ..stroke();
    tailLights();
    headlight(hl + 1, -hw + 7, 1.5, 8);
    headlight(hl + 1, hw - 7, 1.5, 8);
  }

  // Junction, chapter 1: a small green shunter with the cab in the middle and a low hood at each end
  void shunter() {
    s.roundRect(-hl, -hw, l + 1, w, 3);
    bodyFill(c.shunterGreen);
    box(-hl + 2, -hw + 3.5, l * 0.36, w - 7, 2, c.shunterHood);
    grille(-hl + 4, -hw + 5, 8, w - 10, 5, c.dieselGrille);
    box(hl - l * 0.3, -hw + 3.5, l * 0.3 - 2, w - 7, 2, c.shunterHood);
    box(-4, -hw + 1.5, 10, w - 3, 2.5, c.shunterCab);
    glass(3, -hw + 3.5, 2.4, w - 7, 1);
    box(-l * 0.14 - 1, -2, 4, 4, 1, c.exhaust);
    s
      ..save()
      ..beginPath()
      ..rect(hl - 3, -hw, 4, w)
      ..clip();
    for (double y = -hw - 6; y < hw + 6; y += 6) {
      s
        ..fillStyle = (y / 6 + 0.5).floor().isOdd ? c.warningBlack : c.warningYellow
        ..beginPath()
        ..moveTo(hl - 3, y)
        ..lineTo(hl + 2, y + 5)
        ..lineTo(hl + 2, y + 8)
        ..lineTo(hl - 3, y + 3)
        ..fill();
    }
    s.restore();
    tailLights();
    headlight(hl, -hw + 4.5, 1.7, 7);
    headlight(hl, hw - 4.5, 1.7, 7);
  }

  // Junction, chapter 2: a heavy freight hauler, orange with a dark long hood, two fans and a yellow stripe
  void hauler() {
    s.roundRect(-hl, -hw, l + 1, w, 3);
    bodyFill(c.haulerOrange);
    s
      ..fillStyle = c.haulerStripe
      ..fillRect(-hl + 2, -hw + 1, l - 3, 1.3)
      ..fillRect(-hl + 2, hw - 2.3, l - 3, 1.3);
    box(-hl + 2.5, -hw + 4, l - 18, w - 8, 2, c.haulerHood);
    fan(-hl + 9, 0, 3.6, c.haulerHood);
    fan(-hl + 19, 0, 3.6, c.haulerHood);
    box(-hl + 26, -2, 4, 4, 1, c.exhaust);
    box(hl - 15, -hw + 2.5, 12, w - 5, 2.5, c.haulerHood);
    glass(hl - 5.5, -hw + 4.5, 2.6, w - 9, 1);
    tailLights();
    headlight(hl, -hw + 5, 2, 8);
    headlight(hl, hw - 5, 2, 8);
  }

  // Junction, chapter 3: a silver express with a long pointed nose and a blue band
  void comet() {
    body(hl, hw, 22, 0.92);
    bodyFill(c.cometSilver);
    s
      ..fillStyle = c.cometBlue
      ..fillRect(-hl + 2, -hw + 1.4, l - 20, 2)
      ..fillRect(-hl + 2, hw - 3.4, l - 20, 2);
    box(-hl + 4, -hw + 6, l - 26, w - 12, 3, c.cometDark);
    roofBox(-hl + 6, -3, 8, 6, c.cometBlue);
    panto(-1, hw - 3, true);
    windscreen(hl - 19, 6, hl - 4, 7, c.glass);
    oval(hl - 13, -3, 3.5, 1.2, c.glassShineSoft);
    tailLights();
    headlight(hl, -hw + 7, 1.6, 8);
    headlight(hl, hw - 7, 1.6, 8);
  }

  void gold(double t) {
    s.save();
    body(hl, hw, 8, 0.5);
    s
      ..fillGradient(0, -hw, 0, hw, [c.goldDark, c.goldLight, c.goldMid, c.goldDeep], const [0, 0.35, 0.6, 1])
      ..fill()
      ..strokeStyle = c.goldEdge
      ..lineWidth = 0.8
      ..stroke()
      ..clip();
    box(-hl + 3, -hw + 3, l * 0.34, w - 6, 4, c.goldCab);
    s
      ..strokeStyle = c.goldLining
      ..lineWidth = 0.9
      ..roundRect(-hl + 2.5, -hw + 2.5, l - 7, w - 5, 5)
      ..stroke();
    fan(-hl + l * 0.34 + 9, 0, 3.2, c.goldFan);
    fan(-hl + l * 0.34 + 18, 0, 3.2, c.goldFan);
    // a shine sweeping over the body
    final double sx = ((t % 2.5) / 2.5) * (l + 40) - hl - 20;
    s
      ..fillGradient(sx - 8, 0, sx + 8, 0, [c.shineClear, c.shine, c.shineClear], const [0, 0.5, 1])
      ..fillRect(-hl - 2, -hw, l + 4, w)
      ..restore();
    glass(-hl + 4 + l * 0.34, -hw + 4, 4, w - 8, 2);
    star(-hl + 9, 0, 3, c.lamp);
    // little twinkles
    for (final (double ph, double y, double x0) in const [(0.3, -6.0, 1.3), (0.9, 8.0, 1.9), (1.7, -2.0, 0.6)]) {
      final double kk = math.max(0, math.sin((t + ph) * 2.6));
      if (kk < 0.6) {
        continue;
      }
      final double r = 2.6 * (kk - 0.6) / 0.4;
      final double x = -hl + 8 + x0 * 12;
      s
        ..strokeStyle = c.twinkle
        ..lineWidth = 1
        ..beginPath()
        ..moveTo(x - r, y)
        ..lineTo(x + r, y)
        ..moveTo(x, y - r)
        ..lineTo(x, y + r)
        ..stroke();
    }
    headlight(hl - 2, 0, 3.2, 12);
  }
}
