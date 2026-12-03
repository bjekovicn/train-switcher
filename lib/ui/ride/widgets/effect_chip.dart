import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/ride_event.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_colors.dart';
import '/ui/ride/state/ride/ride_state.dart';
import '/ui/ride/widgets/gift_icon_paint.dart';
import '/ui/shared/extensions/game_texts.dart';

/// The timed gifts running now, side by side under the score, always in the same order.
class EffectChips extends StatelessWidget {
  const EffectChips({required this.effects, super.key});

  final List<EffectTimer> effects;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final EffectTimer e in effects)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: EffectChip(key: ValueKey(e.kind), effect: e),
        ),
    ],
  );
}

/// One timed gift: its icon and a bar in its colour that runs out. It blinks in its last seconds.
class EffectChip extends StatefulWidget {
  const EffectChip({required this.effect, super.key});

  final EffectTimer effect;

  @override
  State<EffectChip> createState() => _EffectChipState();
}

class _EffectChipState extends State<EffectChip> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final bool ending = widget.effect.ending;
    if (ending && !reduce && !_blink.isAnimating) {
      _blink.repeat(reverse: true);
    } else if ((!ending || reduce) && _blink.isAnimating) {
      _blink
        ..stop()
        ..value = 0;
    }
    final AppColors colors = context.colors;
    final GiftKind kind = widget.effect.kind;
    final Widget chip = Container(
      height: 28,
      padding: const EdgeInsets.only(left: 3, right: 9),
      decoration: BoxDecoration(
        color: colors.panel.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(14),
        border: ending && reduce ? Border.all(color: colors.accent, width: 2) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: const Size.square(24), painter: _IconPainter(kind, colors)),
          const SizedBox(width: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              width: 52,
              height: 6,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: widget.effect.left),
                duration: const Duration(milliseconds: 120),
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  backgroundColor: colors.text.withValues(alpha: 0.15),
                  color: _color(colors, kind),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: context.l10n.giftName(kind),
      child: FadeTransition(opacity: Tween<double>(begin: 1, end: 0.35).animate(_blink), child: chip),
    );
  }

  static Color _color(AppColors c, GiftKind kind) => switch (kind) {
    GiftKind.rocket => c.accent,
    GiftKind.shield => c.shield,
    GiftKind.slow => c.slowMotion,
    GiftKind.magnet => c.magnet,
    GiftKind.car || GiftKind.life => c.success,
  };
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.kind, this.colors);

  final GiftKind kind;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(0.95);
    paintGiftIcon(canvas, colors, kind);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.kind != kind || old.colors != colors;
}
