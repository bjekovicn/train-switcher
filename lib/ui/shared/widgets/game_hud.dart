import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/round_icon_button.dart';

/// Top bar of a game: pause, score with the combo multiplier, lives, and "Level N of M".
class GameHud extends StatelessWidget {
  const GameHud({
    required this.score,
    required this.multiplier,
    required this.lives,
    required this.maxLives,
    required this.level,
    required this.levels,
    required this.onPause,
    super.key,
  });

  final int score;
  final int multiplier;
  final int lives;
  final int maxLives;
  final int level;
  final int levels;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RoundIconButton(icon: Icons.pause_rounded, label: context.l10n.pause, onPressed: onPause),
              Expanded(
                child: Column(
                  children: [
                    Text(context.l10n.score, style: t.labelSmall?.copyWith(color: context.colors.textMuted)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$score', style: t.headlineSmall?.copyWith(color: context.colors.text)),
                        if (multiplier > 1)
                          Padding(
                            padding: const EdgeInsets.only(left: 6, top: 4),
                            child: Text('x$multiplier', style: t.titleSmall?.copyWith(color: context.colors.accent)),
                          ),
                      ],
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
                      for (int i = 0; i < maxLives; i++)
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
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
          const SizedBox(height: 8),
          Text(context.l10n.levelOf(level, levels), style: t.bodySmall?.copyWith(color: context.colors.textMuted)),
        ],
      ),
    );
  }
}
