import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A small round badge with an icon on a locomotive in the depot yard (the tick, the padlock).
class YardBadge extends StatelessWidget {
  const YardBadge({required this.color, required this.icon, required this.scale, super.key});

  final Color color;
  final IconData icon;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 17 * scale,
      height: 17 * scale,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.background, width: 1.5),
      ),
      child: Icon(icon, size: 11 * scale, color: context.colors.text),
    );
  }
}
