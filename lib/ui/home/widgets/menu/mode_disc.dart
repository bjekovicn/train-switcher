import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The round sign at the left of a mode's button on home (Play, Junction): its icon on dark enamel with a white rim.
class ModeDisc extends StatelessWidget {
  const ModeDisc({required this.icon, required this.size, super.key});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.colors.plate,
      shape: BoxShape.circle,
      border: Border.all(color: context.colors.rim, width: 3),
    ),
    child: Icon(icon, size: size * 0.62, color: context.colors.accent),
  );
}
