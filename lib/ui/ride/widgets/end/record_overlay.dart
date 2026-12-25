import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/ride_rank.dart';
import '/ui/ride/widgets/end/confetti.dart';
import '/ui/ride/widgets/end/rank_line.dart';
import '/ui/shared/widgets/buttons/big_button.dart';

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
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final TextStyle? muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);
    return ColoredBox(
      color: context.colors.background,
      child: Stack(
        children: [
          const Positioned.fill(child: Confetti()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 170, vertical: 20),
            child: Column(
              children: [
                const Spacer(),
                Text(
                  context.l10n.recordTitle,
                  textAlign: TextAlign.center,
                  style: context.textTheme.displaySmall?.copyWith(color: context.colors.accent),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOutCubic,
                  builder: (context, k, _) => Text(
                    '${(widget.score * k).round()}',
                    style: context.textTheme.displayMedium?.copyWith(color: context.colors.text),
                  ),
                ),
                if (widget.prevBest > 0)
                  Text(
                    context.l10n.recordGain(widget.score - widget.prevBest, widget.prevBest),
                    textAlign: TextAlign.center,
                    style: muted?.copyWith(color: context.colors.success),
                  ),
                Text(
                  context.l10n.recordDetails(widget.topKmh, widget.bestStreak),
                  textAlign: TextAlign.center,
                  style: muted,
                ),
                const SizedBox(height: 8),
                RankLine(rank: widget.rank),
                if (widget.extra != null) ...[const SizedBox(height: 10), widget.extra!],
                const Spacer(),
                if (widget.action != null) ...[widget.action!, const SizedBox(height: 8)],
                Row(
                  children: [
                    Expanded(
                      child: BigButton(
                        label: context.l10n.playAgain,
                        primary: true,
                        onPressed: () => _guard(widget.onAgain),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BigButton(label: context.l10n.share, onPressed: () => _guard(widget.onShare)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BigButton(label: context.l10n.mainMenu, onPressed: () => _guard(widget.onMenu)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
