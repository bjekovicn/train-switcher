import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/theme/loco_colors.dart';
import '/ui/shared/widgets/painting/sketch.dart';

/// A small flag next to a national locomotive's name (drawn shapes only, no images).
class FlagPainter extends CustomPainter {
  const FlagPainter(this.code, this.c);

  /// ISO 3166 country code, lower case.
  final String code;
  final LocoColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Sketch s = Sketch(canvas)
      ..save()
      ..rect(0, 0, w, h)
      ..clip();
    void bands(List<Color> cols, {required bool across, List<double> parts = const [1, 1, 1]}) {
      final double sum = parts.reduce((a, b) => a + b);
      double at = 0;
      for (int i = 0; i < cols.length; i++) {
        s.fillStyle = cols[i];
        final double f = parts[i] / sum;
        if (across) {
          s.fillRect(0, at * h, w, f * h + 0.3);
        } else {
          s.fillRect(at * w, 0, f * w + 0.3, h);
        }
        at += f;
      }
    }

    void star(double cx, double cy, double r, double inner, Color col, [double turn = -math.pi / 2]) {
      s
        ..fillStyle = col
        ..beginPath();
      for (int i = 0; i < 10; i++) {
        final double a = turn + i * math.pi / 5;
        final double q = i.isOdd ? r * inner : r;
        if (i == 0) {
          s.moveTo(cx + math.cos(a) * q, cy + math.sin(a) * q);
        } else {
          s.lineTo(cx + math.cos(a) * q, cy + math.sin(a) * q);
        }
      }
      s.fill();
    }

    switch (code) {
      case 'rs':
        bands([c.flagRsRed, c.flagRsBlue, c.white], across: true);
      case 'es':
        bands([c.flagEsRed, c.flagEsYellow, c.flagEsRed], across: true, parts: const [1, 2, 1]);
      case 'fr':
        bands([c.flagFrBlue, c.white, c.flagFrRed], across: false);
      case 'it':
        bands([c.flagItGreen, c.white, c.flagItRed], across: false);
      case 'de':
        bands([c.flagDeBlack, c.flagDeRed, c.flagDeGold], across: true);
      case 'at':
        bands([c.flagAtRed, c.white, c.flagAtRed], across: true);
      case 'ch':
        s
          ..fillStyle = c.flagChRed
          ..fillRect(0, 0, w, h)
          ..fillStyle = c.white
          ..fillRect(w * 0.4, h * 0.18, w * 0.2, h * 0.64)
          ..fillRect(w * 0.18, h * 0.4, w * 0.64, h * 0.2);
      case 'jp':
        s
          ..fillStyle = c.white
          ..fillRect(0, 0, w, h)
          ..fillStyle = c.flagJpRed
          ..beginPath()
          ..arc(w / 2, h / 2, h * 0.3)
          ..fill();
      case 'in':
        bands([c.flagInSaffron, c.white, c.flagInGreen], across: true);
        s
          ..strokeStyle = c.flagInNavy
          ..lineWidth = h * 0.05
          ..beginPath()
          ..arc(w / 2, h / 2, h * 0.13)
          ..stroke();
      case 'no':
        s
          ..fillStyle = c.flagNoRed
          ..fillRect(0, 0, w, h)
          ..fillStyle = c.white
          ..fillRect(w * 0.27, 0, w * 0.18, h)
          ..fillRect(0, h * 0.375, w, h * 0.25)
          ..fillStyle = c.flagNoBlue
          ..fillRect(w * 0.315, 0, w * 0.09, h)
          ..fillRect(0, h * 0.4375, w, h * 0.125);
      case 'cn':
        s
          ..fillStyle = c.flagCnRed
          ..fillRect(0, 0, w, h);
        star(w * 0.17, h * 0.27, h * 0.2, 0.4, c.flagCnYellow);
        for (final (double a, double b) in const [(0.33, 0.1), (0.4, 0.2), (0.4, 0.35), (0.33, 0.45)]) {
          star(w * a, h * b, h * 0.07, 0.4, c.flagCnYellow);
        }
      case 'gb':
        s
          ..fillStyle = c.flagUkBlue
          ..fillRect(0, 0, w, h)
          ..strokeStyle = c.white
          ..lineWidth = h * 0.22
          ..beginPath()
          ..moveTo(0, 0)
          ..lineTo(w, h)
          ..moveTo(w, 0)
          ..lineTo(0, h)
          ..stroke()
          ..strokeStyle = c.flagUkRed
          ..lineWidth = h * 0.08
          ..stroke()
          ..strokeStyle = c.white
          ..lineWidth = h * 0.34
          ..beginPath()
          ..moveTo(w / 2, 0)
          ..lineTo(w / 2, h)
          ..moveTo(0, h / 2)
          ..lineTo(w, h / 2)
          ..stroke()
          ..strokeStyle = c.flagUkRed
          ..lineWidth = h * 0.2
          ..stroke();
      case 'us':
        for (int i = 0; i < 7; i++) {
          s
            ..fillStyle = i.isOdd ? c.white : c.flagUsRed
            ..fillRect(0, i * h / 7, w, h / 7 + 0.2);
        }
        s
          ..fillStyle = c.flagUsBlue
          ..fillRect(0, 0, w * 0.42, h * 4 / 7)
          ..fillStyle = c.white;
        for (int i = 0; i < 3; i++) {
          for (int j = 0; j < 2; j++) {
            s.fillRect(w * 0.06 + i * w * 0.12, h * 0.1 + j * h * 0.25, w * 0.05, w * 0.05);
          }
        }
      case 'tr':
        s
          ..fillStyle = c.flagTrRed
          ..fillRect(0, 0, w, h)
          ..fillStyle = c.white
          ..beginPath()
          ..arc(w * 0.4, h / 2, h * 0.25)
          ..fill()
          ..fillStyle = c.flagTrRed
          ..beginPath()
          ..arc(w * 0.4 + h * 0.06, h / 2, h * 0.2)
          ..fill();
        star(w * 0.4 + h * 0.33, h / 2, h * 0.1, 0.4, c.white, 0);
      case 'kr':
        s
          ..fillStyle = c.white
          ..fillRect(0, 0, w, h)
          ..fillStyle = c.flagKrRed
          ..beginPath()
          ..arc(w / 2, h / 2, h * 0.25, math.pi, 2 * math.pi)
          ..fill()
          ..fillStyle = c.flagKrBlue
          ..beginPath()
          ..arc(w / 2, h / 2, h * 0.25, 0, math.pi)
          ..fill()
          ..fillStyle = c.flagKrBlack;
        for (final (double a, double b) in const [(0.17, 0.2), (0.75, 0.2), (0.17, 0.65), (0.75, 0.65)]) {
          s.fillRect(w * a, h * b, w * 0.08, h * 0.15);
        }
    }
    s
      ..restore()
      ..strokeStyle = c.flagEdge
      ..lineWidth = 0.6
      ..strokeRect(0, 0, w, h);
  }

  @override
  bool shouldRepaint(FlagPainter old) => old.code != code;
}
