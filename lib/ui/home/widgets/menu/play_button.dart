import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The big Play button: a warm gradient, a play disc and a slow breathing glow.
class PlayButton extends StatefulWidget {
  const PlayButton({required this.label, required this.onPressed, this.subtitle, super.key});

  final String label;
  final String? subtitle;
  final VoidCallback onPressed;

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool _down = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> grad = context.colors.playGradient;
    final TextTheme t = context.textTheme;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: const Duration(milliseconds: 90),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final double k = 0.5 + 0.5 * math.sin(_c.value * 2 * math.pi);
              return Container(
                width: double.infinity,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad),
                  boxShadow: [
                    BoxShadow(
                      color: grad.first.withValues(alpha: 0.25 + 0.25 * k),
                      blurRadius: 14 + 12 * k,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Row(
              children: [
                const SizedBox(width: 10),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: context.colors.onAccent, shape: BoxShape.circle),
                  child: Icon(Icons.play_arrow_rounded, size: 38, color: context.colors.accent),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.label.toUpperCase(),
                        style: t.headlineSmall?.copyWith(color: context.colors.onAccent),
                      ),
                      if (widget.subtitle != null)
                        Text(
                          widget.subtitle!,
                          style: t.labelMedium?.copyWith(color: context.colors.onAccent.withValues(alpha: 0.75)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 66),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
