import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The game's logo: TRAIN in white, SWITCHER in gold and RAIL RUSH on a sign. It is a name, so it is never translated.
class HomeLogo extends StatelessWidget {
  const HomeLogo({required this.height, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.appTitle,
    header: true,
    child: CustomPaint(
      size: Size(height * 560 / 236, height),
      painter: _LogoPainter(
        style: context.textTheme.displayMedium!,
        ink: context.colors.ink,
        rim: context.colors.rim,
        silver: context.scenePalette.whiteGlow,
        shade: context.scenePalette.pale,
        gold: context.colors.playGradient,
      ),
    ),
  );
}

/// Draws on 560 × 236 units.
class _LogoPainter extends CustomPainter {
  const _LogoPainter({
    required this.style,
    required this.ink,
    required this.rim,
    required this.silver,
    required this.shade,
    required this.gold,
  });

  final TextStyle style;
  final Color ink;
  final Color rim;
  final Color silver;
  final Color shade;
  final List<Color> gold;

  // [text] stretched into [box]: an outline [stroke] wide, or filled with [fill] from top to bottom
  void _word(Canvas canvas, String text, Rect box, {Color? color, double stroke = 0, List<Color>? fill}) {
    final TextPainter sizer = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final double sx = box.width / sizer.width;
    final double sy = box.height / sizer.height;
    final Paint paint = Paint();
    if (fill != null) {
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: fill,
        stops: const [0.3, 0.78],
      ).createShader(Offset.zero & sizer.size);
    } else {
      paint
        ..color = color!
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = stroke / ((sx + sy) / 2);
    }
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(foreground: paint),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(box.left, box.top)
      ..scale(sx, sy);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
    sizer.dispose();
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 560, size.height / 236);
    const Rect train = Rect.fromLTWH(121, -8, 318, 122);
    const Rect switcher = Rect.fromLTWH(38, 80, 484, 122);
    for (final (Color color, double stroke, double dy) in [(rim, 30.0, 0.0), (ink, 17.0, 5.0), (ink, 17.0, 0.0)]) {
      _word(canvas, 'TRAIN', train.translate(0, dy), color: color, stroke: stroke);
      _word(canvas, 'SWITCHER', switcher.translate(0, dy), color: color, stroke: stroke);
    }
    _word(canvas, 'TRAIN', train, fill: [silver, shade]);
    _word(canvas, 'SWITCHER', switcher, fill: gold);
    final RRect plate = RRect.fromRectAndRadius(const Rect.fromLTWH(177, 192, 206, 40), const Radius.circular(20));
    canvas
      ..drawRRect(plate.inflate(4), Paint()..color = rim)
      ..drawRRect(plate, Paint()..color = ink);
    _word(canvas, 'RAIL RUSH', const Rect.fromLTWH(204, 195, 152, 34), fill: [rim, rim]);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.style != style || old.ink != ink;
}
