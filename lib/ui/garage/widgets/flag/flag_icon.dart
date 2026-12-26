import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/garage/widgets/flag/flag_painter.dart';

/// The small flag of a national locomotive, before its name ([width] wide).
class FlagIcon extends StatelessWidget {
  const FlagIcon({required this.code, this.width = 22, super.key});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size(width, width * 15 / 22), painter: FlagPainter(code, context.locoColors)),
    );
  }
}
