import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/big_button.dart';
import '/ui/shared/widgets/stat_tile.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({
    required this.title,
    required this.text,
    required this.score,
    required this.countLabel,
    required this.count,
    required this.best,
    required this.isRecord,
    required this.onAgain,
    required this.onMenu,
    this.note,
    super.key,
  });

  final String title;
  final String text;
  final int score;
  final String countLabel;
  final int count;
  final int best;
  final bool isRecord;
  final VoidCallback onAgain;
  final VoidCallback onMenu;

  /// An extra line under the stats (the ride shows its top speed).
  final String? note;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 170, vertical: 24),
        child: Column(
          children: [
            const Spacer(),
            Text(title, textAlign: TextAlign.center, style: context.textTheme.displaySmall),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(color: context.colors.textMuted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(label: context.l10n.statScore, value: score),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(label: countLabel, value: count),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: isRecord ? context.l10n.statNewBest : context.l10n.statBest,
                    value: best,
                    highlight: true,
                  ),
                ),
              ],
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(note!, style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent)),
              ),
            const Spacer(),
            BigButton(label: context.l10n.playAgain, primary: true, onPressed: onAgain),
            const SizedBox(height: 12),
            BigButton(label: context.l10n.mainMenu, onPressed: onMenu),
          ],
        ),
      ),
    );
  }
}
