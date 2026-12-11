import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/junction/state/junction/junction_state.dart';
import '/ui/junction/widgets/gift_chips.dart';
import '/ui/junction/widgets/stars_row.dart';
import '/ui/shared/widgets/ad_button.dart';
import '/ui/shared/widgets/big_button.dart';

/// The end of a Junction level: stars or the reason it failed, the gifts it gave, the rewarded offers (double the
/// gifts, skip after 3 fails) and the way on. The buttons wait 0.8 s so a late tap does not skip it.
class JunctionEndOverlay extends StatefulWidget {
  const JunctionEndOverlay({
    required this.state,
    required this.lossText,
    required this.adsOn,
    required this.onDouble,
    required this.onSkip,
    required this.onNext,
    required this.onAgain,
    required this.onLevels,
    super.key,
  });

  final JunctionState state;
  final String lossText;

  /// Rewarded ads can be offered on this phone.
  final bool adsOn;
  final VoidCallback onDouble;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onAgain;
  final VoidCallback onLevels;

  @override
  State<JunctionEndOverlay> createState() => _JunctionEndOverlayState();
}

class _JunctionEndOverlayState extends State<JunctionEndOverlay> {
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

  void _tap(VoidCallback f) {
    if (_ready) {
      f();
    }
  }

  @override
  Widget build(BuildContext context) {
    final JunctionState s = widget.state;
    final l10n = context.l10n;
    final TextTheme t = context.textTheme;
    final String title = !s.won
        ? l10n.junctionFailed
        : (s.level.daily
              ? l10n.junctionDailyComplete
              : (s.level.boss ? l10n.junctionBossBeaten : l10n.junctionComplete));
    final String? note = !s.won
        ? '${widget.lossText} ${l10n.junctionNoPenalty}'.trim()
        : (s.continued ? l10n.junctionContinued : (s.stars < 3 ? l10n.junctionKeepLives : null));
    final bool next = s.won && s.next != null;
    return ColoredBox(
      color: context.colors.background,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 150, vertical: 14),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 420,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, textAlign: TextAlign.center, style: t.displaySmall),
                        if (s.won) ...[const SizedBox(height: 4), StarsRow(count: s.stars, size: 40)],
                        if (note != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            note,
                            textAlign: TextAlign.center,
                            style: t.bodyLarge?.copyWith(color: context.colors.textMuted),
                          ),
                        ],
                        if (s.gifts.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(l10n.junctionGifts, style: t.labelLarge?.copyWith(color: context.colors.accent)),
                          const SizedBox(height: 6),
                          GiftChips(gifts: s.gifts, times: s.doubled ? 2 : 1),
                        ] else if (s.won && !s.level.daily) ...[
                          const SizedBox(height: 8),
                          Text(l10n.junctionReplayNote, style: t.bodyMedium?.copyWith(color: context.colors.textMuted)),
                        ],
                        if (s.bonus.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(l10n.junctionBonus, style: t.labelLarge?.copyWith(color: context.colors.accent)),
                          const SizedBox(height: 6),
                          GiftChips(gifts: s.bonus),
                        ],
                        if (s.extraOpened) ...[
                          const SizedBox(height: 8),
                          Text(l10n.junctionExtraOpen, style: t.titleSmall?.copyWith(color: context.colors.accent)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (s.doubleOffer) ...[
              AdButton(label: l10n.junctionDouble, height: 46, onPressed: () => _tap(widget.onDouble)),
              const SizedBox(height: 8),
            ],
            if (s.canSkip && widget.adsOn) ...[
              AdButton(label: l10n.junctionSkip, height: 46, onPressed: () => _tap(widget.onSkip)),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: next
                      ? BigButton(label: l10n.junctionNext, primary: true, onPressed: () => _tap(widget.onNext))
                      : BigButton(label: l10n.playAgain, primary: true, onPressed: () => _tap(widget.onAgain)),
                ),
                if (next && s.stars < 3) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: BigButton(label: l10n.junctionReplay, onPressed: () => _tap(widget.onAgain)),
                  ),
                ],
                const SizedBox(width: 10),
                Expanded(
                  child: BigButton(label: l10n.junctionLevels, onPressed: () => _tap(widget.onLevels)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
