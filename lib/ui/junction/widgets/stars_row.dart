import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Three stars, [count] of them lit.
class StarsRow extends StatelessWidget {
  const StarsRow({required this.count, this.size = 14, super.key});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count / 3',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 3; i++)
            Icon(Icons.star_rounded, size: size, color: i < count ? context.scenePalette.gold : context.colors.lifeOff),
        ],
      ),
    );
  }
}
