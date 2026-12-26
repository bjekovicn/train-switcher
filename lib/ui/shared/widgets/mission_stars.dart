import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The stars a daily mission gives (1 easy, 2 medium, 3 hard), gold when done. Always as wide as 3 stars, so the
/// texts next to them start on one line.
class MissionStars extends StatelessWidget {
  const MissionStars({required this.count, required this.on, this.size = 16, super.key});

  final int count;
  final bool on;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 3,
      child: Row(
        children: [
          for (int i = 0; i < count; i++)
            Icon(Icons.star_rounded, size: size, color: on ? context.scenePalette.gold : context.colors.lifeOff),
        ],
      ),
    );
  }
}
