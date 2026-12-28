import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Stack(
        children: [
          Row(
            children: [
              RoundIconButton(icon: Icons.pause_rounded, label: context.l10n.pause, onPressed: onPause),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(context.l10n.junctionLevelTitle(level), style: t.titleMedium),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // as wide as the bar on the other side, so the counter stays in the middle
                    const SizedBox(width: 98),
                    CommonFlap(
                      '${'$counted'.padLeft('${level.goal}'.length, '0')}/${level.goal}',
                      style: t.titleLarge!,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 90,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: context.colors.ink, borderRadius: BorderRadius.circular(8)),
                      child: LinearProgressIndicator(
                        value: counted / level.goal,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(5),
                        color: context.colors.accent,
                        backgroundColor: context.colors.button,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // between the stations of the widest maps
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 330),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.junctionHint(level),
                      style: t.titleSmall?.copyWith(color: context.colors.accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.topEnd,
            child: Semantics(
              label: context.l10n.lives(lives),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < level.lives; i++)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(Icons.favorite_rounded, size: 38, color: context.colors.ink),
                        Icon(
                          Icons.favorite_rounded,
                          size: 28,
                          color: i < lives ? context.colors.danger : context.colors.lifeOff,
                        ),
                      ],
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
