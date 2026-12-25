import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/stat_tile.dart';

/// Game over: the reason, score, count and best. The buttons wait 0.8 s so a late tap does not skip it.
class GameOverOverlay extends StatefulWidget {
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
    this.extra,
    this.action,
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

  /// Under the note (the ride shows today's missions); the buttons then sit side by side to make room.
  final Widget? extra;

  /// Just above the buttons (the ride's "Gift for your stash").
  final Widget? action;

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _ready = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: Padding(
        // with the extra block everything sits a little closer, so it fits the stage
        // with the gift offer as well, a little closer still
        padding: EdgeInsets.symmetric(
          horizontal: 170,
          vertical: widget.extra == null ? 24 : (widget.action == null ? 14 : 6),
        ),
        child: Column(
          children: [
            const Spacer(),
            Text(widget.title, textAlign: TextAlign.center, style: context.textTheme.displaySmall),
            const SizedBox(height: 6),
            Text(
              widget.text,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge?.copyWith(color: context.colors.textMuted),
            ),
            SizedBox(height: widget.extra == null ? 16 : 10),
            Row(
              children: [
                Expanded(
                  child: StatTile(label: context.l10n.statScore, value: widget.score),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(label: widget.countLabel, value: widget.count),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    label: widget.isRecord ? context.l10n.statNewBest : context.l10n.statBest,
                    value: widget.best,
                    highlight: true,
                  ),
                ),
              ],
            ),
            if (widget.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(widget.note!, style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent)),
              ),
            if (widget.extra != null) ...[const SizedBox(height: 10), widget.extra!],
            const Spacer(),
            if (widget.action != null) ...[widget.action!, const SizedBox(height: 8)],
            if (widget.extra != null)
              Row(
                children: [
                  Expanded(
                    child: BigButton(
                      label: context.l10n.playAgain,
                      primary: true,
                      onPressed: () => _ready ? widget.onAgain() : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BigButton(label: context.l10n.mainMenu, onPressed: () => _ready ? widget.onMenu() : null),
                  ),
                ],
              )
            else ...[
              BigButton(
                label: context.l10n.playAgain,
                primary: true,
                onPressed: () => _ready ? widget.onAgain() : null,
              ),
              const SizedBox(height: 12),
              BigButton(label: context.l10n.mainMenu, onPressed: () => _ready ? widget.onMenu() : null),
            ],
          ],
        ),
      ),
    );
  }
}
