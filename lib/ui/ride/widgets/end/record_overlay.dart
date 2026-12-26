import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap_roll.dart';
import '/ui/ride/state/ride_rank.dart';
import '/ui/ride/widgets/end/confetti.dart';
import '/ui/ride/widgets/end/rank_line.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/overlays/ticket_sheet.dart';

/// Game over with a new record: confetti, the points counting up, the gain over the old best, the
/// place on the leaderboard, and Share. The buttons wait 0.8 s so a late tap does not skip it.
class RecordOverlay extends StatefulWidget {
  const RecordOverlay({
    required this.score,
    required this.prevBest,
    required this.topKmh,
    required this.bestStreak,
    required this.rank,
    required this.onAgain,
    required this.onShare,
    required this.onMenu,
    this.extra,
    this.action,
    this.header,
    this.onFlip,
    super.key,
  });

  final int score;
  final int prevBest;
  final int topKmh;
  final int bestStreak;
  final RideRank rank;
  final VoidCallback onAgain;
  final VoidCallback onShare;
  final VoidCallback onMenu;

  /// Under the leaderboard place (today's missions).
  final Widget? extra;

  /// Just above the buttons (the ride's "Gift for your stash").
  final Widget? action;

  /// Above the title (a locomotive this game unlocked).
  final Widget? header;

  /// A quiet click at every step of the counting score.
  final VoidCallback? onFlip;

  @override
  State<RecordOverlay> createState() => _RecordOverlayState();
}

class _RecordOverlayState extends State<RecordOverlay> {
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

  void _guard(VoidCallback f) {
    if (_ready) {
      f();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TicketSheet(
      width: 540,
      front: const Confetti(),
      children: (context) => [
        ?widget.header,
        Text(
          context.l10n.recordTitle,
          textAlign: TextAlign.center,
          style: context.textTheme.headlineMedium?.copyWith(color: context.colors.accent),
        ),
        const SizedBox(height: 8),
        CommonFlapRoll(value: widget.score, style: context.textTheme.displayMedium!, onFlip: widget.onFlip),
        const SizedBox(height: 8),
        if (widget.prevBest > 0)
          Builder(
            builder: (context) => Text(
              context.l10n.recordGain(widget.score - widget.prevBest, widget.prevBest),
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall?.copyWith(color: context.colors.success),
            ),
          ),
        Text(
          context.l10n.recordDetails(widget.topKmh, widget.bestStreak),
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        RankLine(rank: widget.rank),
        if (widget.extra != null) ...[const SizedBox(height: 8), widget.extra!],
        const SizedBox(height: 10),
        if (widget.action != null) ...[widget.action!, const SizedBox(height: 10)],
        Row(
          children: [
            Expanded(
              child: BigButton(label: context.l10n.playAgain, primary: true, onPressed: () => _guard(widget.onAgain)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BigButton(label: context.l10n.share, onPressed: () => _guard(widget.onShare)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BigButton(label: context.l10n.mainMenu, onPressed: () => _guard(widget.onMenu)),
            ),
          ],
        ),
      ],
    );
  }
}
