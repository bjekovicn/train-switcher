import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/entities/mission_progress_entity.dart';
import '/core/extensions/context_extensions.dart';

/// "Today's missions" with a star for each that can be earned today (1 easy, 2 medium, 3 hard), gold when
/// earned.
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
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(context.l10n.missionsTitle, style: context.textTheme.titleSmall),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        for (int i = 0; i < all; i++)
                          Icon(
                            Icons.star_rounded,
                            size: 19,
                            color: i < got ? context.colors.accent : context.colors.lifeOff,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
