import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Big yellow text that pops in and fades out (new level, rush). A new [key] plays it again.
class BannerPop extends StatelessWidget {
  const BannerPop({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2200),
        builder: (context, k, child) {
          final double opacity = k < 0.12 ? (reduce ? 1 : k / 0.12) : (k > 0.8 ? (1 - k) / 0.2 : 1);
          final double scale = reduce
              ? 1
              : (k < 0.12 ? 0.7 + 0.36 * k / 0.12 : (k < 0.2 ? 1.06 - 0.06 * (k - 0.12) / 0.08 : 1));
          return Opacity(
            opacity: opacity.clamp(0, 1),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.textTheme.headlineMedium?.copyWith(
            color: context.colors.accent,
            shadows: [
              for (final Offset o in const [Offset(2, 0), Offset(-2, 0), Offset(0, -2), Offset(0, 2), Offset(0, 5)])
                Shadow(color: context.colors.ink, offset: o),
            ],
          ),
        ),
      ),
    );
  }
}
