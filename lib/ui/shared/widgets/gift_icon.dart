import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_colors.dart';
import '/ui/shared/widgets/painting/gift_icon_paint.dart';

/// A gift's icon as a widget ([size] across): on the effect chips, the daily reward and the statistics.
class GiftIcon extends StatelessWidget {
  const GiftIcon(this.kind, {this.size = 24, super.key});

  final GiftKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GiftPainter(kind, context.colors));
  }
}

class _GiftPainter extends CustomPainter {
  const _GiftPainter(this.kind, this.colors);

  final GiftKind kind;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / 25);
    paintGiftIcon(canvas, colors, kind);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GiftPainter old) => old.kind != kind || old.colors != colors;
}
