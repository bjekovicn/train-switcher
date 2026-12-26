import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/ride/widgets/hud/speedo_dial_painter.dart';

/// A round speedometer at the top right with the speed on split-flap cards. Every tap adds speed (up to the tap limit); while it still can,
/// it glows and says "TAP +".
class Speedometer extends StatefulWidget {
  const Speedometer({required this.kmh, required this.max, required this.canBoost, required this.onTap, super.key});

  final int kmh;
  final int max;
  final bool canBoost;
  final VoidCallback onTap;

  @override
  State<Speedometer> createState() => _SpeedometerState();
}

class _SpeedometerState extends State<Speedometer> with TickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);
  late final AnimationController _bump = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
  bool _tapped = false;

  @override
  void dispose() {
    _pulse.dispose();
    _bump.dispose();
    super.dispose();
  }

  void _onTap() {
    setState(() => _tapped = true);
    _bump.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final bool top = widget.kmh >= widget.max;
    final TextTheme t = context.textTheme;
    return Semantics(
      button: true,
      label: '${widget.kmh} ${context.l10n.kmh}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _onTap(),
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulse, _bump]),
          builder: (context, child) {
            final double glow = widget.canBoost && !_tapped ? 0.4 + 0.6 * _pulse.value : 0;
            final double scale = 1 + 0.08 * (1 - _bump.value) * (_bump.isAnimating ? 1 : 0);
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.plate,
                  border: Border.all(
                    color: Color.lerp(context.colors.rim, context.colors.accent, glow)!,
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                  boxShadow: [
                    BoxShadow(color: context.colors.ink, spreadRadius: 6),
                    BoxShadow(color: context.colors.ink, spreadRadius: 6, offset: const Offset(0, 3)),
                  ],
                ),
                child: child,
              ),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: SpeedoDialPainter(fraction: widget.kmh / widget.max, colors: context.colors),
                ),
              ),
              Positioned(
                bottom: 9,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonFlap.number(widget.kmh, digits: 3, style: t.titleSmall!),
                    Text(
                      context.l10n.kmh,
                      style: t.labelSmall?.copyWith(color: top ? context.colors.accent : context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (widget.canBoost)
                Positioned(
                  bottom: -20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: context.colors.accent, borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      _tapped ? '+' : context.l10n.speedTap,
                      style: t.labelSmall?.copyWith(color: context.colors.onAccent),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
