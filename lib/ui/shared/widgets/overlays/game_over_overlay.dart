import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap_roll.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/overlays/flap_stat.dart';
import '/ui/shared/widgets/overlays/ticket_sheet.dart';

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
    this.header,
    this.onFlip,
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

  /// Under the note (the ride shows today's missions).
  final Widget? extra;

  /// Just above the buttons (the ride's "Gift for your stash").
  final Widget? action;

  /// Above the title (a locomotive this game unlocked).
  final Widget? header;

  /// A quiet click at every step of the counting score.
  final VoidCallback? onFlip;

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
    void guard(VoidCallback f) => _ready ? f() : null;
    return TicketSheet(
      children: (context) => [
        ?widget.header,
        Text(widget.title, textAlign: TextAlign.center, style: context.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          widget.text,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(color: context.colors.textMuted),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FlapStat(label: widget.countLabel, value: widget.count),
            Semantics(
              label: context.l10n.statScore,
              child: CommonFlapRoll(
                value: widget.score,
                style: context.textTheme.displayMedium!,
                onFlip: widget.onFlip,
              ),
            ),
            FlapStat(label: widget.isRecord ? context.l10n.statNewBest : context.l10n.statBest, value: widget.best),
          ],
        ),
        if (widget.note != null) ...[
          const SizedBox(height: 10),
          Text(
            widget.note!,
            textAlign: TextAlign.center,
            style: context.textTheme.titleSmall?.copyWith(color: context.colors.accent),
          ),
        ],
        if (widget.extra != null) ...[const SizedBox(height: 10), widget.extra!],
        const SizedBox(height: 12),
        if (widget.action != null) ...[widget.action!, const SizedBox(height: 10)],
        Row(
          children: [
            Expanded(
              child: BigButton(label: context.l10n.playAgain, primary: true, onPressed: () => guard(widget.onAgain)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: BigButton(label: context.l10n.mainMenu, onPressed: () => guard(widget.onMenu)),
            ),
          ],
        ),
      ],
    );
  }
}
