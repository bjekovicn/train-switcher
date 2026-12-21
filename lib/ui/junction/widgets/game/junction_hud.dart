import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/junction_texts.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';

/// Top of a Junction level: pause, the level and trains delivered toward the goal, the task, and the lives.
class JunctionHud extends StatelessWidget {
  const JunctionHud({
    required this.level,
    required this.counted,
    required this.lives,
    required this.onPause,
    super.key,
  });

  final JunctionLevel level;
  final int counted;
  final int lives;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RoundIconButton(icon: Icons.pause_rounded, label: context.l10n.pause, onPressed: onPause),
          Expanded(
            child: Column(
              children: [
                Text(
                  context.l10n.junctionLevelTitle(level).toUpperCase(),
                  style: t.labelSmall?.copyWith(color: context.colors.textMuted),
                ),
                Text('$counted / ${level.goal}', style: t.headlineSmall?.copyWith(color: context.colors.text)),
                const SizedBox(height: 4),
                SizedBox(
                  width: 240,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: counted / level.goal,
                      minHeight: 7,
                      color: context.colors.accent,
                      backgroundColor: context.colors.button,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.l10n.junctionTask(level),
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(color: context.colors.accent),
                ),
              ],
            ),
          ),
          Semantics(
            label: context.l10n.lives(lives),
            child: SizedBox(
              width: 92,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (int i = 0; i < level.lives; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, top: 10),
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 24,
                        color: i < lives ? context.colors.danger : context.colors.lifeOff,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
