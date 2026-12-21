import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/core/extensions/context_extensions.dart';

/// "Today's missions" with the stars earned today out of 6 (1 easy, 2 medium, 3 hard).
class MissionsButton extends StatelessWidget {
  const MissionsButton({required this.missions, required this.onPressed, super.key});

  final List<MissionProgressEntity> missions;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final int got = missions.fold(0, (s, m) => s + (m.done ? m.stars : 0));
    final int all = missions.fold(0, (s, m) => s + m.stars);
    return Semantics(
      button: true,
      label: '${context.l10n.missionsTitle}, $got / $all',
      excludeSemantics: true,
      child: Material(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.missionsTitle, style: context.textTheme.titleSmall),
                const SizedBox(width: 10),
                Icon(Icons.star_rounded, size: 20, color: got > 0 ? context.colors.accent : context.colors.lifeOff),
                const SizedBox(width: 2),
                Text('$got / $all', style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
