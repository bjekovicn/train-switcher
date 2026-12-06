import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/garage/widgets/flag_painter.dart';

/// The small flag of a national locomotive, before its name.
class FlagIcon extends StatelessWidget {
  const FlagIcon({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: const Size(22, 15), painter: FlagPainter(code, context.locoColors)),
    );
  }
}
