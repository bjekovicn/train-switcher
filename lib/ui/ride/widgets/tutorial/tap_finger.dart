import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A finger that keeps tapping; its tip is at the top-left corner of where it is placed.
class TapFinger extends StatefulWidget {
  const TapFinger({super.key});

  @override
  State<TapFinger> createState() => _TapFingerState();
}

class _TapFingerState extends State<TapFinger> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final double k = reduce ? 0 : (1 - (2 * _c.value - 1).abs());
          return Transform.translate(
            offset: Offset(-12, 8 * (1 - k)),
            child: Transform.scale(scale: 1 - 0.1 * k, alignment: Alignment.topLeft, child: child),
          );
        },
        child: Icon(
          Icons.touch_app_rounded,
          size: 44,
          color: context.colors.text,
          shadows: [
            Shadow(color: context.colors.shade.withValues(alpha: 0.6), blurRadius: 4, offset: const Offset(0, 3)),
          ],
        ),
      ),
    );
  }
}
