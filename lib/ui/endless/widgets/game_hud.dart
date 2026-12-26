import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';
import '/ui/shared/widgets/game/combo_badge.dart';

/// Top bar of a game: pause, the combo badge, score, lives, and "Level N of M".
class GameHud extends StatelessWidget {
  const GameHud({
    required this.score,
    required this.multiplier,
    required this.lives,
    required this.maxLives,
    required this.level,
    required this.levels,
    required this.onPause,
    this.comboSeg = 0,
    this.comboEvery = 5,
    this.comboMax = 5,
    this.comboUpId = 0,
    this.comboLostId = 0,
    super.key,
  });

  final int score;
  final int multiplier;
  final int lives;
  final int maxLives;
  final int level;
  final int levels;
  final VoidCallback onPause;

  /// Combo badge: dashes filled toward the next multiplier, and ids that play its animations.
  final int comboSeg;
  final int comboEvery;
  final int comboMax;
  final int comboUpId;
  final int comboLostId;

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
              const SizedBox(width: 8),
              ComboBadge(
                multiplier: multiplier,
                seg: comboSeg,
                every: comboEvery,
                max: comboMax,
                upId: comboUpId,
                lostId: comboLostId,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(context.l10n.score, style: t.labelSmall?.copyWith(color: context.colors.textMuted)),
                    Text('$score', style: t.headlineSmall?.copyWith(color: context.colors.text)),
                  ],
                ),
              ),
              const SizedBox(width: 52),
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
