import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Combo multiplier in a ring left of the score, with dashes that fill up to the next level. It pops
/// when [upId] changes and bursts with a short "Combo lost" when [lostId] changes.
class ComboBadge extends StatefulWidget {
  const ComboBadge({
    required this.multiplier,
    required this.seg,
    required this.every,
    required this.max,
    this.upId = 0,
    this.lostId = 0,
    super.key,
  });

  final int multiplier;

  /// Dashes filled (0..[every]).
  final int seg;
  final int every;
  final int max;
  final int upId;
  final int lostId;

  @override
  State<ComboBadge> createState() => _ComboBadgeState();
}

class _ComboBadgeState extends State<ComboBadge> with TickerProviderStateMixin {
  late final AnimationController _up = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final AnimationController _lost = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final AnimationController _glow = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void initState() {
    super.initState();
    _syncGlow();
  }

  @override
  void didUpdateWidget(ComboBadge old) {
    super.didUpdateWidget(old);
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.upId != old.upId && !reduce) {
      _up.forward(from: 0);
    }
    if (widget.lostId != old.lostId) {
      _lost.forward(from: 0);
    }
    _syncGlow();
  }

  void _syncGlow() {
    if (widget.multiplier >= widget.max) {
      if (!_glow.isAnimating) {
        _glow.repeat(reverse: true);
      }
    } else {
      _glow.stop();
      _glow.value = 0;
    }
  }

  @override
  void dispose() {
    _up.dispose();
    _lost.dispose();
    _glow.dispose();
    super.dispose();
  }

  Color _color(BuildContext context) => switch (widget.multiplier) {
    <= 1 => context.colors.textMuted,
    2 => context.colors.trainGreen,
    3 => context.colors.trainYellow,
    4 => context.colors.trainOrange,
    _ => context.colors.trainRed,
  };

  @override
  Widget build(BuildContext context) {
    final Color c = _color(context);
    return Semantics(
      label: context.l10n.comboLabel(widget.multiplier),
      child: SizedBox(
        width: 44,
        height: 44,
        child: AnimatedBuilder(
          animation: Listenable.merge([_up, _lost, _glow]),
          builder: (context, _) {
            final double pop = _up.isAnimating ? 1 + 0.35 * (1 - (2 * _up.value - 1).abs()) : 1;
            final double lost = _lost.value;
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                if (_lost.isAnimating && lost < 0.36)
                  Positioned(
                    top: 0,
                    child: Transform.scale(
                      scale: 1 + 1.2 * lost / 0.36,
                      child: Opacity(
                        opacity: 1 - lost / 0.36,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: context.colors.textMuted, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                Transform.scale(
                  scale: pop,
                  child: Opacity(
                    opacity: widget.multiplier <= 1 ? 0.6 : 1,
                    child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colors.panel.withValues(alpha: 0.82),
                        border: Border.all(color: c, width: 2),
                        boxShadow: widget.multiplier >= widget.max
                            ? [
                                BoxShadow(
                                  color: c.withValues(alpha: 0.5 + 0.4 * _glow.value),
                                  blurRadius: 8 + 10 * _glow.value,
                                ),
                              ]
                            : null,
                      ),
                      child: Text('x${widget.multiplier}', style: context.textTheme.labelLarge?.copyWith(color: c)),
                    ),
                  ),
                ),
                Positioned(
                  top: 38,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < widget.every; i++)
                        Container(
                          width: 6,
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: i < widget.seg ? c : context.colors.text.withValues(alpha: 0.18),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_lost.isAnimating)
                  Positioned(
                    top: 46,
                    child: Opacity(
                      opacity: lost < 0.7 ? 1 : (1 - lost) / 0.3,
                      child: Text(
                        context.l10n.comboLost,
                        softWrap: false,
                        style: context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
