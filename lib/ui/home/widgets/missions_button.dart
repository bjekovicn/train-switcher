import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_mission.dart';
import '/core/extensions/context_extensions.dart';

/// "Today's missions" with a star per mission (filled when done).
class MissionsButton extends StatelessWidget {
  const MissionsButton({required this.missions, required this.onPressed, super.key});

  final List<MissionProgress> missions;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final int done = missions.where((m) => m.done).length;
    return Semantics(
      button: true,
      label: '${context.l10n.missionsTitle}, $done / ${missions.length}',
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
                for (final MissionProgress m in missions)
                  Icon(Icons.star_rounded, size: 20, color: m.done ? context.colors.accent : context.colors.lifeOff),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
